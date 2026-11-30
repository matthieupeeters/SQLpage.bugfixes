//! The [handlebars](https://sql-page.com/custom_components.sql) component templates of
//! [SQLPage](https://sql-page.com) and the custom helpers they rely on.
//!
//! - [`templates`]: the component templates, read from the `pg_sqlpage.templates` table
//!   (created and seeded by `sqlpage/pg_sqlpage.sql`)
//! - [`template_helpers`]: the custom handlebars helpers available to every template
//! - [`render`]: renders a template with its properties and the rows in its `each_row` property
//! - [`app_config`]: the settings read by the helpers
//!
//! # Example
//!
//! ```
//! use sqlpage::{app_config::AppConfig, render::render_template, templates::AllTemplates};
//!
//! // In an application: AllTemplates::load_from_database(&config, &client).await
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
pub mod render;
pub mod template_helpers;
pub mod templates;
