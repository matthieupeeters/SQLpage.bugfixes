//! The SQL functions of the `sqlpage` PostgreSQL extension, created in the `sqlpage` schema.

use crate::app_config::AppConfig;
use crate::render::render_template;
use crate::templates::AllTemplates;
use anyhow::Context as _;
use pgrx::JsonB;
use pgrx::prelude::*;
use std::cell::RefCell;

pgrx::extension_sql_file!("../sqlpage/pg_sqlpage.sql", name = "templates", bootstrap);

thread_local! {
    // The helpers are registered once per backend. Templates are recompiled on every call,
    // so that changes to sqlpage.templates are visible immediately.
    static TEMPLATES: RefCell<AllTemplates> = RefCell::new(AllTemplates::init(&AppConfig::default()));
}

/// Renders the component `component` of `sqlpage.templates` with its properties in `data`.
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
    TEMPLATES.with_borrow_mut(|templates| {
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
    use pgrx::prelude::*;

    fn render(sql: &str) -> String {
        Spi::get_one::<String>(sql).unwrap().unwrap()
    }

    #[pg_test]
    fn renders_a_built_in_component() {
        let html = render(
            r#"SELECT sqlpage.render('list', '{"title": "Users", "each_row": [{"title": "Alice"}]}')"#,
        );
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

    #[pg_test(error = "The component 'missing' does not exist in sqlpage.templates")]
    fn rendering_a_missing_component_is_an_error() {
        Spi::run("SELECT sqlpage.render('missing', '{}')").unwrap();
    }
}
