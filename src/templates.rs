use crate::app_config::AppConfig;
use crate::template_helpers::register_all_helpers;
use anyhow::Context;
use handlebars::{Handlebars, Template, template::TemplateElement};
use std::collections::HashMap;
use std::sync::Arc;

pub struct SplitTemplate {
    pub before_list: Template,
    pub list_content: Template,
    pub after_list: Template,
}

impl SplitTemplate {
    #[must_use]
    pub fn name(&self) -> Option<&str> {
        self.before_list.name.as_deref()
    }
}

pub fn split_template(mut original: Template) -> SplitTemplate {
    let mut elements_after = Vec::new();
    let mut mapping_after = Vec::new();
    let mut items_template = None;
    let found = original.elements.iter().position(is_template_list_item);
    if let Some(idx) = found {
        elements_after = original.elements.split_off(idx + 1);
        mapping_after = original.mapping.split_off(idx + 1);
        if let Some(TemplateElement::HelperBlock(tpl)) = original.elements.pop() {
            original.mapping.pop();
            items_template = tpl.template;
        }
    }
    let mut before_list = original.clone();
    let mut list_content = items_template.unwrap_or_default();
    let mut after_list = Template::new();
    let original_name = original.name.unwrap_or_default();
    before_list.name = Some(format!("{original_name} before each block"));
    list_content.name = Some(format!("{original_name} each block"));
    after_list.name = Some(format!("{original_name} after each block"));
    after_list.elements = elements_after;
    after_list.mapping = mapping_after;
    // Each part renders in a fresh render context, which is where handlebars
    // registers inline partials, so every part has to define them again.
    prepend_inline_partials(&before_list, &mut list_content);
    prepend_inline_partials(&before_list, &mut after_list);
    SplitTemplate {
        before_list,
        list_content,
        after_list,
    }
}

fn prepend_inline_partials(defining: &Template, using: &mut Template) {
    let (elements, mapping): (Vec<_>, Vec<_>) = defining
        .elements
        .iter()
        .zip(&defining.mapping)
        .filter(|(element, _)| is_inline_partial(element))
        .map(|(element, position)| (element.clone(), position.clone()))
        .unzip();
    using.elements.splice(0..0, elements);
    using.mapping.splice(0..0, mapping);
}

fn is_inline_partial(element: &TemplateElement) -> bool {
    use handlebars::template::Parameter::Name;
    matches!(element,
                    TemplateElement::DecoratorBlock(decorator)
                        if matches!(&decorator.name, Name(name) if name == "inline"))
}

fn is_template_list_item(element: &TemplateElement) -> bool {
    use Parameter::Name;
    use handlebars::template::Parameter;
    matches!(element,
                    TemplateElement::HelperBlock(tpl)
                        if matches!(&tpl.name, Name(name) if name == "each_row"))
}

#[allow(clippy::module_name_repetitions)]
pub struct AllTemplates {
    pub handlebars: Handlebars<'static>,
    split_templates: HashMap<String, Arc<SplitTemplate>>,
}

/// Reads every component template. Created and seeded with the built-in components by `sqlpage/pg_sqlpage.sql`.
pub const TEMPLATES_QUERY: &str = "SELECT name, source FROM pg_sqlpage.templates";

impl AllTemplates {
    /// Registers the helpers, without any component template
    #[must_use]
    pub fn init(config: &AppConfig) -> Self {
        let mut handlebars = Handlebars::new();
        register_all_helpers(&mut handlebars, config);
        Self {
            handlebars,
            split_templates: HashMap::new(),
        }
    }

    /// Compiles every component template stored in the `pg_sqlpage.templates` table
    pub async fn load_from_database(
        config: &AppConfig,
        client: &tokio_postgres::Client,
    ) -> anyhow::Result<Self> {
        let rows = client
            .query(TEMPLATES_QUERY, &[])
            .await
            .context("Unable to read the component templates from pg_sqlpage.templates")?;
        let mut this = Self::init(config);
        for row in rows {
            let name: String = row.try_get("name")?;
            let source: String = row.try_get("source")?;
            this.add_template(&name, &source)?;
        }
        Ok(this)
    }

    /// Compiles a component template, replacing any template with the same name
    pub fn add_template(&mut self, name: &str, source: &str) -> anyhow::Result<()> {
        log::debug!("Compiling template \"{name}\"");
        let tpl = Template::compile_with_name(source, name.to_string())
            .with_context(|| format!("Unable to compile the component '{name}'"))?;
        self.split_templates
            .insert(name.to_string(), Arc::new(split_template(tpl)));
        Ok(())
    }

    pub fn get_template(&self, name: &str) -> anyhow::Result<Arc<SplitTemplate>> {
        self.split_templates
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
fn test_split_template() {
    let template = Template::compile(
        "Hello {{name}} ! \
        {{#each_row}}<li>{{this}}</li>{{/each_row}}\
        end",
    )
    .unwrap();
    let split = split_template(template);
    assert_eq!(
        split.before_list.elements,
        Template::compile("Hello {{name}} ! ").unwrap().elements
    );
    assert_eq!(
        split.list_content.elements,
        Template::compile("<li>{{this}}</li>").unwrap().elements
    );
    assert_eq!(
        split.after_list.elements,
        Template::compile("end").unwrap().elements
    );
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
