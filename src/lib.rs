//! The [handlebars](https://sql-page.com/custom_components.sql) component templates of
//! [SQLPage](https://sql-page.com) and the custom helpers they rely on.
//!
//! - [`templates`]: the component templates, read from the `pg_sqlpage.templates` table
//!   (created and seeded by `sqlpage/pg_sqlpage.sql`) and split around their `{{#each_row}}` block
//! - [`template_helpers`]: the custom handlebars helpers available to every template
//! - [`render`]: renders a split template with top-level data followed by a stream of rows
//! - [`app_config`]: the settings read by the helpers
//!
//! # Example
//!
//! ```
//! use sqlpage::{app_config::AppConfig, render::SplitTemplateRenderer, templates::AllTemplates};
//! use std::sync::Arc;
//!
//! // In an application: AllTemplates::load_from_database(&config, &client).await
//! let mut templates = AllTemplates::init(&AppConfig::default());
//! templates
//!     .add_template("list", "<h1>{{title}}</h1>{{#each_row}}<li>{{title}}</li>{{/each_row}}")
//!     .unwrap();
//! let list = templates.get_template("list").unwrap();
//! let mut html = Vec::new();
//! let mut renderer = SplitTemplateRenderer::new(list, Arc::new(templates), 0, 0);
//! renderer.render_start(&mut html, serde_json::json!({"title": "Users"})).unwrap();
//! renderer.render_item(&mut html, serde_json::json!({"title": "Alice"})).unwrap();
//! renderer.render_end(&mut html).unwrap();
//! assert_eq!(String::from_utf8(html).unwrap(), "<h1>Users</h1><li>Alice</li>");
//! ```

pub mod app_config;
pub mod render;
pub mod template_helpers;
pub mod templates;
