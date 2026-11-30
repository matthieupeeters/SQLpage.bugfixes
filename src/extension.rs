//! The SQL functions of the `sqlpage` PostgreSQL extension, created in the `sqlpage` schema.
//!
//! The helpers read their settings from these PostgreSQL configuration parameters:
//!
//! | Parameter | Default | Who can change it |
//! | --- | --- | --- |
//! | `sqlpage.site_prefix` | `/` | any user |
//! | `sqlpage.environment` | `development` (or `production`) | any user |
//! | `sqlpage.max_uploaded_file_size` | `5MB` | any user |
//! | `sqlpage.markdown_allow_dangerous_html` | `off` | superusers |
//! | `sqlpage.markdown_allow_dangerous_protocol` | `off` | superusers |

use crate::app_config::{AppConfig, DevOrProd, normalize_site_prefix};
use crate::render::render_template;
use crate::templates::AllTemplates;
use anyhow::Context as _;
use pgrx::JsonB;
use pgrx::guc::{GucContext, GucFlags, GucRegistry, GucSetting};
use pgrx::prelude::*;
use std::cell::RefCell;
use std::ffi::CString;

pgrx::extension_sql_file!("../sqlpage/pg_sqlpage.sql", name = "templates", bootstrap);

// The defaults match AppConfig::default()
static SITE_PREFIX: GucSetting<Option<CString>> = GucSetting::<Option<CString>>::new(Some(c"/"));
static ENVIRONMENT: GucSetting<DevOrProd> = GucSetting::<DevOrProd>::new(DevOrProd::Development);
static MAX_UPLOADED_FILE_SIZE: GucSetting<i32> = GucSetting::<i32>::new(5 * 1024 * 1024);
static MARKDOWN_ALLOW_DANGEROUS_HTML: GucSetting<bool> = GucSetting::<bool>::new(false);
static MARKDOWN_ALLOW_DANGEROUS_PROTOCOL: GucSetting<bool> = GucSetting::<bool>::new(false);

#[pg_guard]
pub extern "C-unwind" fn _PG_init() {
    GucRegistry::define_string_guc(
        c"sqlpage.site_prefix",
        c"Path under which the site is served.",
        c"Used by the helpers that generate links to the static files of SQLPage.",
        &SITE_PREFIX,
        GucContext::Userset,
        GucFlags::default(),
    );
    GucRegistry::define_enum_guc(
        c"sqlpage.environment",
        c"Whether components show details meant for developers.",
        c"",
        &ENVIRONMENT,
        GucContext::Userset,
        GucFlags::default(),
    );
    GucRegistry::define_int_guc(
        c"sqlpage.max_uploaded_file_size",
        c"Maximum size of uploaded files, announced by forms.",
        c"",
        &MAX_UPLOADED_FILE_SIZE,
        0,
        i32::MAX,
        GucContext::Userset,
        GucFlags::UNIT_BYTE,
    );
    GucRegistry::define_bool_guc(
        c"sqlpage.markdown_allow_dangerous_html",
        c"Whether the markdown helper keeps raw HTML.",
        c"",
        &MARKDOWN_ALLOW_DANGEROUS_HTML,
        GucContext::Suset,
        GucFlags::default(),
    );
    GucRegistry::define_bool_guc(
        c"sqlpage.markdown_allow_dangerous_protocol",
        c"Whether the markdown helper keeps links with dangerous protocols, such as javascript:.",
        c"",
        &MARKDOWN_ALLOW_DANGEROUS_PROTOCOL,
        GucContext::Suset,
        GucFlags::default(),
    );
}

fn current_config() -> AppConfig {
    let site_prefix = SITE_PREFIX.get().unwrap_or_default();
    AppConfig {
        max_uploaded_file_size: usize::try_from(MAX_UPLOADED_FILE_SIZE.get()).unwrap_or_default(),
        environment: ENVIRONMENT.get(),
        site_prefix: normalize_site_prefix(&site_prefix.to_string_lossy()),
        markdown_allow_dangerous_html: MARKDOWN_ALLOW_DANGEROUS_HTML.get(),
        markdown_allow_dangerous_protocol: MARKDOWN_ALLOW_DANGEROUS_PROTOCOL.get(),
    }
}

thread_local! {
    // The helpers are registered again when the settings change. Templates are recompiled on
    // every call, so that changes to sqlpage.templates are visible immediately.
    static TEMPLATES: RefCell<Option<(AppConfig, AllTemplates)>> = const { RefCell::new(None) };
}

/// Renders the component `component` with its properties in `data`.
/// The rows of the component are passed in `data->'each_row'`.
#[pg_extern(stable)]
fn render(
    component: &str,
    data: JsonB,
    component_index: default!(i32, 0),
    csp_nonce: default!(i64, 0),
) -> anyhow::Result<String> {
    let component_index =
        usize::try_from(component_index).context("component_index must not be negative")?;
    let config = current_config();
    TEMPLATES.with_borrow_mut(|cached| {
        if cached.as_ref().is_none_or(|(c, _)| *c != config) {
            let templates = AllTemplates::init(&config);
            *cached = Some((config, templates));
        }
        let (_, templates) = cached.as_mut().expect("initialized above");
        let template = templates.load_from_database(component)?;
        let mut html = Vec::new();
        render_template(
            templates,
            &template,
            &mut html,
            data.0,
            component_index,
            csp_nonce.cast_unsigned(),
        )?;
        Ok(String::from_utf8(html)?)
    })
}

#[cfg(any(test, feature = "pg_test"))]
#[pg_schema]
mod tests {
    use crate::app_config::AppConfig;
    use pgrx::prelude::*;

    fn render(sql: &str) -> String {
        Spi::get_one::<String>(sql).unwrap().unwrap()
    }

    const LIST: &str =
        r#"SELECT sqlpage.render('list', '{"title": "Users", "each_row": [{"title": "Alice"}]}')"#;

    #[pg_test]
    fn renders_a_built_in_component() {
        let html = render(LIST);
        assert!(html.contains("Users") && html.contains("Alice"), "{html}");
    }

    #[pg_test]
    fn renders_the_current_source_of_a_component() {
        Spi::run(
            "INSERT INTO sqlpage.templates VALUES \
             ('greeting', 'Hello {{name}} {{@component_index}} {{@csp_nonce}}')",
        )
        .unwrap();
        let sql = r#"SELECT sqlpage.render('greeting', '{"name": "SQL"}', 2, 7)"#;
        assert_eq!(render(sql), "Hello SQL 2 7");
        Spi::run("UPDATE sqlpage.templates SET source = 'Bye {{name}}' WHERE name = 'greeting'")
            .unwrap();
        assert_eq!(render(sql), "Bye SQL");
    }

    #[pg_test]
    fn templates_override_built_in_components() {
        Spi::run("INSERT INTO sqlpage.templates VALUES ('list', 'custom {{title}}')").unwrap();
        assert_eq!(render(LIST), "custom Users");
        Spi::run("DELETE FROM sqlpage.templates WHERE name = 'list'").unwrap();
        assert!(render(LIST).contains("Alice"));
    }

    #[pg_test]
    fn pg_dump_keeps_only_the_custom_templates() {
        let dumped = Spi::get_one::<Vec<String>>(
            "SELECT array_agg(c::regclass::text) FROM pg_extension, unnest(extconfig) c \
             WHERE extname = 'sqlpage'",
        );
        assert_eq!(dumped, Ok(Some(vec!["sqlpage.templates".to_string()])));
    }

    #[pg_test]
    fn renders_for_roles_without_privileges() {
        Spi::run("CREATE ROLE sqlpage_test_reader").unwrap();
        Spi::run("SET ROLE sqlpage_test_reader").unwrap();
        assert!(render(LIST).contains("Alice"));
    }

    #[pg_test]
    fn default_settings_match_the_default_config() {
        assert_eq!(super::current_config(), AppConfig::default());
    }

    #[pg_test]
    fn helpers_follow_the_settings() {
        Spi::run(
            "INSERT INTO sqlpage.templates VALUES ('settings', \
             '{{app_config \"site_prefix\"}} {{app_config \"environment\"}} \
             {{app_config \"max_uploaded_file_size\"}}')",
        )
        .unwrap();
        let sql = "SELECT sqlpage.render('settings', '{}')";
        assert_eq!(render(sql), "/ development 5242880");
        Spi::run("SET sqlpage.site_prefix = 'a b'").unwrap();
        Spi::run("SET sqlpage.environment = 'production'").unwrap();
        Spi::run("SET sqlpage.max_uploaded_file_size = '1kB'").unwrap();
        assert_eq!(render(sql), "/a%20b/ production 1024");
        Spi::run("RESET ALL").unwrap();
        assert_eq!(render(sql), "/ development 5242880");
    }

    #[pg_test(error = "The component 'missing' does not exist")]
    fn rendering_a_missing_component_is_an_error() {
        Spi::run("SELECT sqlpage.render('missing', '{}')").unwrap();
    }
}
