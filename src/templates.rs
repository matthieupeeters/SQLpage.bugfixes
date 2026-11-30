use crate::app_config::AppConfig;
use crate::template_helpers::register_all_helpers;
use anyhow::Context;
use handlebars::{Handlebars, Template, template::TemplateElement};
use include_dir::{Dir, include_dir};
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

const STATIC_TEMPLATES: Dir<'_> = include_dir!("$CARGO_MANIFEST_DIR/sqlpage/templates");

impl AllTemplates {
    pub fn init(config: &AppConfig) -> anyhow::Result<Self> {
        let mut handlebars = Handlebars::new();
        register_all_helpers(&mut handlebars, config);
        let mut this = Self {
            handlebars,
            split_templates: HashMap::new(),
        };
        this.preregister_static_templates()?;
        Ok(this)
    }

    /// Embeds pre-defined templates directly in the binary
    pub fn preregister_static_templates(&mut self) -> anyhow::Result<()> {
        for file in STATIC_TEMPLATES.files() {
            if file.path().extension().is_none_or(|ext| ext != "handlebars") {
                continue;
            }
            let name = file
                .path()
                .file_stem()
                .unwrap()
                .to_string_lossy()
                .to_string();
            let source = String::from_utf8_lossy(file.contents());
            self.add_template(&name, &source)?;
        }
        Ok(())
    }

    /// Compiles a custom component template, replacing any template with the same name
    pub fn add_template(&mut self, name: &str, source: &str) -> anyhow::Result<()> {
        log::debug!("Compiling template \"{name}\"");
        let tpl = Template::compile_with_name(source, name.to_string())?;
        self.split_templates
            .insert(name.to_string(), Arc::new(split_template(tpl)));
        Ok(())
    }

    pub fn get_static_template(&self, name: &str) -> anyhow::Result<Arc<SplitTemplate>> {
        self.split_templates
            .get(name)
            .cloned()
            .with_context(|| format!("Unable to get the component '{name}'"))
    }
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
fn every_static_template_is_registered() {
    let templates = AllTemplates::init(&crate::app_config::tests::test_config()).unwrap();
    for name in ["shell", "list", "table", "form", "card", "chart"] {
        templates.get_static_template(name).unwrap();
    }
    assert!(templates.get_static_template("README").is_err());
}
