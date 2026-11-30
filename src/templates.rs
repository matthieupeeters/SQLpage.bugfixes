use crate::app_config::AppConfig;
use crate::template_helpers::register_all_helpers;
use anyhow::Context;
use handlebars::{Handlebars, Template};
use pgrx::spi::Spi;
use std::collections::HashMap;
use std::sync::Arc;

#[allow(clippy::module_name_repetitions)]
pub struct AllTemplates {
    pub handlebars: Handlebars<'static>,
    templates: HashMap<String, Arc<Template>>,
}

/// Reads the source of a component template: from `sqlpage.templates`, or else from the built-in
/// components in `sqlpage.default_templates`. Both tables are created by `sqlpage/pg_sqlpage.sql`
/// when the extension is created.
pub const TEMPLATE_QUERY: &str = "SELECT COALESCE(
    (SELECT source FROM sqlpage.templates WHERE name = $1),
    (SELECT source FROM sqlpage.default_templates WHERE name = $1)
) AS source";

impl AllTemplates {
    /// Registers the helpers, without any component template
    #[must_use]
    pub fn init(config: &AppConfig) -> Self {
        let mut handlebars = Handlebars::new();
        register_all_helpers(&mut handlebars, config);
        Self {
            handlebars,
            templates: HashMap::new(),
        }
    }

    /// Compiles the current source of a component, from [`TEMPLATE_QUERY`].
    /// Must be called from a PostgreSQL backend.
    pub fn load_from_database(&mut self, name: &str) -> anyhow::Result<Arc<Template>> {
        let source = Spi::connect(|client| {
            client
                .select(TEMPLATE_QUERY, Some(1), &[name.into()])?
                .next()
                .map(|row| row.get_by_name::<String, _>("source"))
                .transpose()
        })
        .context("Unable to read the component templates")?
        .flatten()
        .with_context(|| format!("The component '{name}' does not exist"))?;
        self.add_template(name, &source)?;
        self.get_template(name)
    }

    /// Compiles a component template, replacing any template with the same name
    pub fn add_template(&mut self, name: &str, source: &str) -> anyhow::Result<()> {
        log::debug!("Compiling template \"{name}\"");
        let tpl = Template::compile_with_name(source, name.to_string())
            .with_context(|| format!("Unable to compile the component '{name}'"))?;
        self.templates.insert(name.to_string(), Arc::new(tpl));
        Ok(())
    }

    pub fn get_template(&self, name: &str) -> anyhow::Result<Arc<Template>> {
        self.templates
            .get(name)
            .cloned()
            .with_context(|| format!("Unable to get the component '{name}'"))
    }
}

/// The built-in templates inserted by the seed script, as `(name, source)` pairs
#[cfg(test)]
pub(crate) fn seed_templates() -> Vec<(&'static str, &'static str)> {
    const SEED: &str = include_str!("../sqlpage/pg_sqlpage.sql");
    let mut parts = SEED.split("$template$");
    let mut templates = Vec::new();
    while let (Some(before), Some(source)) = (parts.next(), parts.next()) {
        let name = before
            .rsplit("('")
            .next()
            .and_then(|n| n.strip_suffix("', "))
            .expect("seed rows start with ('<name>', ");
        templates.push((name, source));
    }
    templates
}

#[test]
fn every_seeded_template_compiles() {
    let seeded = seed_templates();
    assert_eq!(seeded.len(), 38);
    let mut templates = AllTemplates::init(&crate::app_config::tests::test_config());
    for (name, source) in seeded {
        templates.add_template(name, source).unwrap();
    }
    for name in ["shell", "list", "table", "form", "card", "chart"] {
        templates.get_template(name).unwrap();
    }
    assert!(templates.get_template("missing").is_err());
}
