//! Rendering of a component template. The rows of the component are passed in its
//! `each_row` property, and the template loops over them with `{{#each each_row}}`.

use crate::templates::AllTemplates;
use handlebars::{JsonValue, RenderError, Renderable, Template};
use std::io::Write;

struct HandlebarWriterOutput<W: Write>(W);

impl<W: Write> handlebars::Output for HandlebarWriterOutput<W> {
    fn write(&mut self, seg: &str) -> std::io::Result<()> {
        Write::write_all(&mut self.0, seg.as_bytes())
    }
}

/// Renders `template` with `data`, exposing `@component_index` and `@csp_nonce` to it
pub fn render_template<W: Write>(
    templates: &AllTemplates,
    template: &Template,
    writer: W,
    data: JsonValue,
    component_index: usize,
    nonce: u64,
) -> Result<(), RenderError> {
    log::trace!(
        "Rendering a template{} with the following parameters: {data}",
        template
            .name
            .as_deref()
            .map(|n| format!(" ('{n}')"))
            .unwrap_or_default(),
    );
    let ctx = handlebars::Context::from(data);
    let mut render_context = handlebars::RenderContext::new(None);
    let blk = render_context
        .block_mut()
        .expect("context created without block");
    blk.set_local_var("component_index", component_index.into());
    blk.set_local_var("csp_nonce", nonce.into());
    let mut output = HandlebarWriterOutput(writer);
    template.render(
        &templates.handlebars,
        &ctx,
        &mut render_context,
        &mut output,
    )
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::app_config;
    use serde_json::json;

    fn render(template: &str, data: JsonValue) -> anyhow::Result<String> {
        let template = Template::compile(template)?;
        let templates = AllTemplates::init(&app_config::tests::test_config());
        let mut output = Vec::new();
        render_template(&templates, &template, &mut output, data, 3, 0)?;
        Ok(String::from_utf8(output)?)
    }

    #[test]
    fn test_render_rows() -> anyhow::Result<()> {
        let output = render(
            "Hello {{name}} !\
        {{#each each_row}} ({{x}} : {{../name}} : {{@../component_index}}) {{/each}}\
        Goodbye {{name}}",
            json!({"name": "SQL", "each_row": [{"x": 1}, {"x": 2}]}),
        )?;
        assert_eq!(
            output,
            "Hello SQL ! (1 : SQL : 3)  (2 : SQL : 3) Goodbye SQL"
        );
        Ok(())
    }

    #[test]
    fn inline_partials_render_inside_each_row() -> anyhow::Result<()> {
        let output = render(
            "{{#*inline \"item\"}}[{{x}}]{{/inline}}\
            {{> item x=\"start\"}}{{#each each_row}}{{> item}}{{/each}}{{> item x=\"end\"}}",
            json!({"each_row": [{"x": 1}, {"x": 2}]}),
        )?;
        assert_eq!(output, "[start][1][2][end]");
        Ok(())
    }

    #[test]
    fn test_delayed() -> anyhow::Result<()> {
        let output = render(
            "{{#each each_row}}<b> {{x}} {{#delay}} {{x}} </b>{{/delay}}{{/each}}{{flush_delayed}}",
            json!({"each_row": [{"x": 1}, {"x": 2}]}),
        )?;
        assert_eq!(output, "<b> 1 <b> 2  2 </b> 1 </b>");
        Ok(())
    }
}
