//! The [handlebars](https://sql-page.com/custom_components.sql) component templates of
//! [SQLPage](https://sql-page.com) and the custom helpers they rely on.
//!
//! - [`templates`]: the built-in component templates, split around their `{{#each_row}}` block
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
//! let templates = Arc::new(AllTemplates::init(&AppConfig::default()).unwrap());
//! let list = templates.get_static_template("list").unwrap();
//! let mut html = Vec::new();
//! let mut renderer = SplitTemplateRenderer::new(list, templates, 0, 0);
//! renderer.render_start(&mut html, serde_json::json!({"title": "Users"})).unwrap();
//! renderer.render_item(&mut html, serde_json::json!({"title": "Alice"})).unwrap();
//! renderer.render_end(&mut html).unwrap();
//! assert!(String::from_utf8(html).unwrap().contains("Alice"));
//! ```

pub mod app_config;
pub mod render;
pub mod template_helpers;
pub mod templates;
