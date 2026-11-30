//! A [pgrx](https://github.com/pgcentralfoundation/pgrx) PostgreSQL extension that renders the
//! [handlebars](https://sql-page.com/custom_components.sql) component templates of
//! [SQLPage](https://sql-page.com) with the custom helpers they rely on.
//!
//! ```sql
//! CREATE EXTENSION sqlpage;
//! SELECT sqlpage.render('list', '{"title": "Users", "each_row": [{"title": "Alice"}]}');
//! ```
//!
//! - [`extension`]: the SQL functions and configuration parameters of the extension
//! - [`templates`]: the component templates, read from the `sqlpage.templates` table of custom
//!   components, or else from the built-in components in `sqlpage.default_templates`
//!   (both created by `sqlpage/pg_sqlpage.sql`)
//! - [`template_helpers`]: the custom handlebars helpers available to every template
//! - [`render`]: renders a template with its properties and the rows in its `each_row` property
//! - [`app_config`]: the settings read by the helpers
//!
//! # Example
//!
//! ```
//! use sqlpage::{app_config::AppConfig, render::render_template, templates::AllTemplates};
//!
//! // In the extension: templates.load_from_database("list")
//! let mut templates = AllTemplates::init(&AppConfig::default());
//! templates
//!     .add_template("list", "<h1>{{title}}</h1>{{#each each_row}}<li>{{title}}</li>{{/each}}")
//!     .unwrap();
//! let list = templates.get_template("list").unwrap();
//! let mut html = Vec::new();
//! let data = serde_json::json!({"title": "Users", "each_row": [{"title": "Alice"}]});
//! render_template(&templates, &list, &mut html, data, 0, 0).unwrap();
//! assert_eq!(String::from_utf8(html).unwrap(), "<h1>Users</h1><li>Alice</li>");
//! ```

pub mod app_config;
pub mod extension;
pub mod render;
pub mod template_helpers;
pub mod templates;

::pgrx::pg_module_magic!(name, version);

/// Required by `cargo pgrx test`
#[cfg(test)]
pub mod pg_test {
    pub fn setup(_options: Vec<&str>) {}

    #[must_use]
    pub fn postgresql_conf_options() -> Vec<&'static str> {
        vec![]
    }
}
