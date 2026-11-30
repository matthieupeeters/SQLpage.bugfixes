-- Bootstrap script of the sqlpage extension, run by CREATE EXTENSION sqlpage.
-- The sqlpage schema is created from sqlpage.control.
-- Each row is a component: its name and its handlebars source, rendered by sqlpage.render.
-- Components loop over the rows passed in their `each_row` property with {{#each each_row}}.
-- The shell components receive the rendered page contents as raw HTML in `body`.

-- Custom components, and overrides of the built-in components with the same name.
-- pg_dump keeps its rows.
CREATE TABLE sqlpage.templates (
    name text PRIMARY KEY,
    source text NOT NULL
);
SELECT pg_catalog.pg_extension_config_dump('sqlpage.templates', '');

-- Built-in components, recreated by CREATE EXTENSION.
CREATE TABLE sqlpage.default_templates (
    name text PRIMARY KEY,
    source text NOT NULL
);

GRANT USAGE ON SCHEMA sqlpage TO PUBLIC;
GRANT SELECT ON sqlpage.templates, sqlpage.default_templates TO PUBLIC;

INSERT INTO sqlpage.default_templates (name, source) VALUES
('alert', $template$<div {{~#if id}} id="{{id}}" {{/if}} class="alert alert-{{default color "info"}} {{class}} {{~#if dismissible}}
  alert-dismissible{{/if~}} {{~#if important}} alert-important{{/if~}} " role="alert">

  {{~#if icon~}}
  <div class="icon alert-icon">
    {{~icon_img icon~}}
  </div>
  {{~/if~}}

  <div class="overflow-auto">
    {{~#if title~}}
    <h4 class="alert-title" {{~#if important~}}style="color:inherit" {{/if~}}>{{title}}</h4>
    {{~/if~}}

    {{~#if description~}}
    <div class="alert-description">
      {{~description~}}
    </div>
    {{~/if~}}

    {{~#if description_md~}}
    <div class="alert-description" style="margin-bottom: -1rem;">
      {{{~markdown description_md~}}}
    </div>
    {{~/if~}}

    {{~#if link~}}
    <a href="{{link}}" class="btn btn-sm alert-link mt-2 px-2 {{~#if important~}}text-{{default color 'info'}}{{/if~}}">
      {{default link_text "Ok"}}
    </a>
    {{~/if~}}

    {{~#each each_row~}}
    <a href="{{link}}" class="btn btn-sm btn-{{default color 'primary'}} mt-2 mx-1 px-2">{{default title "Ok"}}</a>
    {{~/each~}}
  </div>

  {{~#if dismissible~}}
  <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="{{default close_label 'Close'}}"></button>
  {{~/if~}}
</div>
$template$),
('big_number', $template$<div {{#if id}} id="{{id}}" {{/if~}}
  class="row g-3 h-100 mb-2
  {{~#if columns}} row-cols-1 row-cols-sm-2 row-cols-lg-{{columns~}} {{/if~}}
  {{~#if class}} {{class}} {{/if}}
">
{{#each each_row}}
  <div class="col {{~#if class}} {{class}}{{/if}}"
  {{#unless ../columns}}style="min-width: 9rem;"{{/unless}}
  {{~#if id}} id="{{id}}"{{/if~}}
  >
    <div class="card flex-fill {{#if ../wrap}}h-100 {{/if}}{{#if color}}bg-{{color}}-lt{{/if}}" style="--tblr-card-spacer-y: 1rem;">
      <div class="card-body d-flex flex-column">
        
        {{#if title}}
        <div class="d-flex align-items-center">
          <div class="subheader me-2{{#unless ../wrap}} text-truncate{{/unless}}"{{#if ../wrap}} style="overflow-wrap: anywhere;"{{/if}}>
            {{#if title_link}}
              <a href="{{title_link}}" class="text-decoration-none d-inline-flex align-items-center" style="min-width: 24px; min-height: 24px;"
                 {{#if title_link_new_tab}}
                   target="_blank" rel="noopener noreferrer"
                 {{/if}}
              >
                {{title}}
              </a>
            {{else}}
              {{title}}
            {{/if}}
          </div>

          {{#if dropdown_item}}
          <div class="ms-auto lh-1">
            <div class="dropdown">
              <a class="dropdown-toggle text-secondary" href="#" data-bs-toggle="dropdown" aria-haspopup="true" aria-expanded="false">{{dropdown_item.[0].label}}</a>
              <div class="dropdown-menu dropdown-menu-end">
                {{#each dropdown_item}}
                {{#if link}}
                <a class="dropdown-item {{#if active}}active{{/if}}" href="{{link}}">{{label}}</a>
                {{else}}
                <span class="dropdown-item {{#if active}}active{{/if}}">{{label}}</span>
                {{/if}}
                {{/each}}
              </div>
            </div>
          </div>
          {{/if}}
        </div>
        {{/if}}
       
        <div class="d-flex align-items-center mt-1">
          <div class="h1 {{#if description}}mb-3{{else}}mb-0{{/if}} mt-auto text-nowrap text-truncate {{#if color}}text-{{color}}{{/if}}">
            {{#if value_link}}
              <a href="{{value_link}}"
                 class="text-decoration-none"
                 {{#if value_link_new_tab}} target="_blank" rel="noopener noreferrer"
               {{/if}}
               >
                {{value}}{{#if unit}} {{unit}}{{/if}}
              </a>
            {{else}}
              {{value}}{{#if unit}} {{unit}}{{/if}}
            {{/if}}
          </div>

          {{#if (and change_percent (not description))}}
          <div class="ms-auto">
            {{#if change_percent}}
            <span class="text-{{#if (gte change_percent 0)}}success{{else}}danger{{/if}} d-inline-flex align-items-center lh-1">
              {{change_percent}}%
              {{#if (gte change_percent 0)}}
                  {{~icon_img 'trending-up'~}}
              {{else}}
                  {{~icon_img 'trending-down'~}}
              {{/if}}
            </span>
            {{/if}}
          </div>
          {{/if}}
        </div>
       
        {{#if description}}
        <div class="d-flex flex-wrap mb-2" title="{{description}}">
          <div class="me-2{{#unless ../wrap}} text-truncate{{/unless}}"{{#if ../wrap}} style="overflow-wrap: anywhere;"{{/if}}>{{description}}</div>
          {{#if change_percent}}
          <div class="ms-auto">
            <span class="text-{{#if (gte change_percent 0)}}success{{else}}danger{{/if}} d-inline-flex align-items-center lh-1">
              {{change_percent}}%
              {{#if (gte change_percent 0)}}
                  {{~icon_img 'trending-up'~}}
              {{else}}
                  {{~icon_img 'trending-down'~}}
              {{/if}}
            </span>
          </div>
          {{/if}}
        </div>
        {{/if}}

        {{#if progress_percent}}
        <div class="progress progress-sm">
          <div class="progress-bar bg-{{progress_color}}" style="width: {{progress_percent}}%" role="progressbar" aria-valuenow="{{progress_percent}}" aria-valuemin="0" aria-valuemax="100" aria-label="{{progress_percent}}% Complete">
            <span class="visually-hidden">{{progress_percent}}% Complete</span>
          </div>
        </div>
        {{/if}}
      </div>
    </div>
  </div>
{{/each}}
</div>
$template$),
('breadcrumb', $template$<nav {{#if id}}id="{{id}}"{{/if}} aria-label="breadcrumb" class="my-1 {{class}}">
  <ol class="breadcrumb">
  {{#each each_row}}
    <li class="breadcrumb-item{{#if active}} active{{/if}}" {{#if active}}aria-current="page"{{/if}}>
		<a href="
        {{~#if link~}}
                {{link}}
          {{~else~}}
              ?link={{title}}
        {{~/if~}}"
        {{~#if description}} title="{{description}}"{{/if~}}
    >{{title}}</a>
	</li>
  {{/each}}
  </ol>
</nav>
$template$),
('button', $template$<div class="btn-list mb-2 {{#if justify}}justify-content-{{justify}}{{/if}} {{class}}">
{{#each each_row}}
    {{#if form}}
    <button type="submit" form="{{form}}" {{#if link}}formaction="{{link}}"{{/if}} 
    {{else}}
    <a{{#unless disabled}} href="{{link}}"{{/unless}}
    {{/if}}
        class="btn text-wrap{{#if disabled}} disabled{{/if}}
        {{~#if color}} btn-{{color}}{{/if}}
        {{~#if ../size}} btn-{{../size}}{{/if}}
        {{~#if outline}} btn-outline-{{outline}}{{/if}}
        {{~#if ../shape}} btn-{{../shape}}{{/if}}
        {{~#if narrow}} btn-icon{{/if}}
        {{~#if space_after}} me-auto{{/if}}"
        {{~#if disabled}}{{#if form}} disabled{{else}} aria-disabled="true" tabindex="-1"{{/if}}{{/if}}
        {{~#if id}} id="{{id}}"{{/if}}
        {{~#if target}} target="{{target}}"{{/if}}
        {{~#if download}} download="{{download}}"{{/if}}
        {{~#if rel}} rel="{{rel}}"{{/if}}
        {{~#if tooltip}} data-bs-toggle="tooltip" data-bs-placement="top" title="{{tooltip}}"{{/if}}
        {{~#if modal}} data-bs-toggle="modal" data-bs-target="#{{modal}}"{{/if}}
        role="button">
        {{~#if image~}}
            <span {{~#if title}} class="me-1"{{/if}}>
                {{~#if (eq ../size 'sm')}}
                    <img width=16 height=16 src="{{image}}" alt="{{image_alt}}">
                {{~else~}}
                    <img width=24 height=24 src="{{image}}" alt="{{image_alt}}">
                {{~/if~}}
            </span>
        {{~/if~}}
        {{~#if icon~}}
            <span {{~#if (not narrow)}} class="me-1"{{/if}}>{{~icon_img icon~}}</span>
        {{~/if~}}
        {{~title~}}
        {{~#if icon_after ~}}
            <span class="ms-1">{{~icon_img icon_after~}}</span>
        {{~/if}}
    {{#if form}}
    </button>
    {{else}}
    </a>
    {{/if}}
{{/each}}
</div>
$template$),
('card', $template${{#if title}}
    <h2 class="mt-3 mb-0">{{title}}</h2>
{{/if}}
{{#if description}}
    <p>{{description}}</p>
{{/if}}
{{#if description_md}}
    {{{markdown description_md}}}
{{/if}}
<div class="row gx-2 gy-2 mt-1 mb-3 {{class}}
    {{~#if columns~}}
        {{#if (gt columns 2)}} row-cols-sm-2 {{/if}}
        row-cols-lg-{{columns}}
    {{/if}}">
    {{#each each_row}}
        <div class="
        {{#unless ../columns}}
            {{~#if width~}}
                {{~#if (lt width 6)}} col-12 col-md-6 {{/if~}}
                col-lg-{{width~}}
            {{~else~}}
                col-12 col-md-6 col-lg-3
            {{~/if~}}
        {{/unless}} {{class}}"
        {{~#if id}} id="{{id}}"{{/if}}>
            <div class="card h-100
                {{~#if active}} card-active {{/if~}}
                {{~#if background_color}}
                    bg-{{background_color}} text-{{background_color}}-fg
                {{~else}}
                    {{#if (all embed (not title) (not icon))}}
                        bg-transparent border-0
                    {{/if}}
                {{/if}}
                "
                {{#if (and embed (ne embed_mode "iframe"))}}data-pre-init="embed" data-embed="{{embed}}"{{/if}}>
                {{#if link}}
                    <a href="{{link}}"{{#if target}} target="{{target}}"{{/if}} style="text-decoration: inherit; color: inherit">
                {{/if}}
                {{#if top_image}}
                    <img src="{{top_image}}" alt="{{top_image_alt}}" class="card-img-top"{{#if top_image_width}} width="{{top_image_width}}"{{/if}}{{#if top_image_height}} height="{{top_image_height}}"{{/if}}{{#if top_image_lazy}} loading="lazy"{{/if}}/>
                {{/if}}
                {{#if color}}
                    {{#if (not embed)}}
                         <div class="card-status-start bg-{{color}}"></div>
                    {{/if}}
                {{/if}}
                <div class="card-body {{#if (all embed (not title) (not icon))}}p-0{{/if}}">
                    {{#if title}}<h2 class="card-title fs-3 me-3">{{title}}</h2>{{/if}}
                    <div class="card-content remove-bottom-margin{{#if (and icon (not title))}} pe-4{{/if}}"{{#if (and embed (ne embed_mode "iframe"))}} data-embed-content{{/if}}>
                        {{~description~}}
                        {{~#if description_md~}}
                            {{{markdown description_md}}}
                        {{~/if~}}
                    </div>
                    {{~#if embed ~}}
                    {{~#if (eq embed_mode "iframe")}}
                        <iframe src="{{embed}}" title="{{default embed_title (default title 'Embedded content')}}"
                            width="{{#if width}}{{width}}{{else}}100%{{/if}}"
                            {{~#if height}} height="{{height}}"{{/if~}}
                            {{~#if allow}} allow="{{allow}}"{{/if~}}
                            {{~#if sandbox}} sandbox="{{sandbox}}"{{/if~}}
                            {{~#if style}} style="{{style}}"{{/if~}}
                        >
                        </iframe>
                    {{~else~}}
                        <div class="d-flex justify-content-center h-100 align-items-center card-loading-placeholder" data-embed-loading>
                            <div class="spinner-border" role="status" style="width: 3rem; height: 3rem;">
                                <span class="visually-hidden">Loading...</span>
                            </div>
                        </div>
                    {{~/if~}}
                    {{~/if~}}
                </div>
                {{#if link}}
                    </a>
                {{/if}}
                {{#if footer}}
                    <div class="card-footer text-muted py-2">
                    {{#if footer_link}}
                            <a href="{{footer_link}}">{{footer}}</a>
                    {{else}}
                            {{footer}}
                    {{/if}}
                    </div>
                {{/if}}
                {{#if footer_md}}
                    <div class="card-footer text-muted py-2 remove-bottom-margin">
                        {{{markdown footer_md}}}
                    </div>
                {{/if}}
                {{#if icon}}
                    <div class="ribbon bg-{{color}} fs-2">
                        {{~icon_img icon~}}
                    </div>
                {{/if}}
            </div>
        </div>
    {{/each}}
</div>
$template$),
('carousel', $template$<div class="card my-2 col-md-{{default width 12}}{{#if center}} mx-auto{{/if}} {{class}}" {{#if id}}id="{{id}}"{{/if}}>
    <div class="card-body">
        {{#if title}}
            <div class="d-flex align-items-center">
                <div class="subheader">{{title}}</div>
            </div>
        {{/if}}
        <div id="_sqlpage_carousel_{{@component_index}}" class="carousel slide{{#if fade}} carousel-fade{{/if}}" {{#if auto}}data-bs-ride="carousel"{{/if}} {{#if delay}}data-bs-interval="{{delay}}"{{/if}}>
            <div class="carousel-indicators{{#if indicators}} carousel-indicators-{{indicators}}{{/if}}{{#if vertical}} carousel-indicators-vertical{{/if}}">
                {{#each each_row}}
                    <button type="button" data-bs-target="#_sqlpage_carousel_{{@../component_index}}" data-bs-slide-to="{{@index}}" aria-label="Slide {{plus @index 1}}" {{#if (eq @index 0)}}class="active"{{/if}}></button>
                    {{#delay}}
                        {{flush_delayed}}
                        <div class="carousel-item {{#if (eq @index 0)}}active{{/if}}">
                            <img class="d-block w-100 object-fit-cover" alt="{{image_alt}}" src="{{image}}" {{#if width}}width="{{width}}"{{/if}} {{#if height}}height="{{height}}"{{/if}} />
                            {{#if title}}
                            <div class="carousel-caption-background d-none d-md-block"></div>
                            <div class="carousel-caption d-none d-md-block">
                                <h5>{{title}}</h5>
                                {{#if description_md}}<p>{{{markdown description_md}}}</p>{{else}}{{#if description}}<p>{{description}}</p>{{/if}}{{/if}}
                            </div>
                            {{/if}}
                        </div>
                    {{/delay}}
                {{/each}}
            </div>
            <div class="carousel-inner">{{flush_delayed}}</div>
        </div>
    </div>
    {{#if controls}}
        <button type="button" class="carousel-control-prev" data-bs-target="#_sqlpage_carousel_{{@component_index}}" data-bs-slide="prev">
            <span class="carousel-control-prev-icon" aria-hidden="true"></span>
            <span class="visually-hidden">Previous</span>
        </button>
        <button type="button" class="carousel-control-next" data-bs-target="#_sqlpage_carousel_{{@component_index}}" data-bs-slide="next">
            <span class="carousel-control-next-icon" aria-hidden="true"></span>
            <span class="visually-hidden">Next</span>
        </button>
    {{/if}}
</div>
$template$),
('chart', $template$<div 
    {{#if id}}id="{{id}}"{{/if}}
    class="card my-2 {{class}}" 
    data-pre-init="chart" 
    data-sqlpage-js="{{static_path 'apexcharts.js'}}"
>
    <div class="card-body">
        <div class="d-flex">
            <h3 class="card-title">{{title}}</h3>
        </div>
        <div class="chart" style="height: {{default height 250}}px;">
            <div class="d-flex justify-content-center h-100 align-items-center">
                <div class="spinner-border" role="status" style="width: 3rem; height: 3rem;">
                    <span class="visually-hidden">Loading...</span>
                </div>
            </div>
            <data hidden>
{
    "type": {{stringify type}},
    "time": {{stringify time}},
    "labels": {{stringify labels}},
    "marker": {{stringify marker}},
    "xtitle": {{stringify xtitle}},
    "ytitle": {{stringify ytitle}},
    "ztitle": {{stringify ztitle}},
    "xticks": {{stringify xticks}},
    "yticks": {{stringify yticks}},
    "ystep": {{stringify ystep}},
    "xmin": {{stringify xmin}},
    "ymin": {{stringify ymin}},
    "xmax": {{stringify xmax}},
    "ymax": {{stringify ymax}},
    "toolbar": {{stringify toolbar}},
    "show_legend": {{stringify show_legend}},
    "logarithmic": {{stringify logarithmic}},
    "horizontal": {{stringify horizontal}},
    "stacked": {{stringify stacked}},
    "height": {{stringify (default height 250)}},
    "colors": {{stringify (to_array color)}},
    "points": [
    {{~#each each_row~}}
        {{~#if (gt @index 0)}},{{/if~}}
        {{~#if (default xline (default yline false)) includeZero=true~}}
        {
            "xline": {{~stringify xline}}, "xline_end": {{~stringify xline_end}},
            "yline": {{~stringify yline}}, "yline_end": {{~stringify yline_end}},
            "label": {{~stringify label}}, "color": {{~stringify color}}
        }
        {{~else~}}
        [
            {{~ stringify (default series (default ../title "")) ~}},
            {{~ stringify (default x label) ~}},
            {{~ stringify (default y value) ~}}
            {{~#if (or color z link)}}, {{~ stringify color ~}} {{~/if~}}
            {{~#if (or z link)}}, {{~ stringify z ~}} {{~/if~}}
            {{~#if link}}, {{~ stringify link ~}} {{~/if~}}
        ]
        {{~/if~}}
    {{~/each~}}
    ]
}
            </data>
        </div>
    </div>
</div>
$template$),
('code', $template$<div class="code-component my-1 {{class}}" {{#if id}}id="{{id}}"{{/if}}>
    {{#each each_row}}
        {{#if title}}<h2>{{title}}</h2>{{/if}}
        {{#if description}}<p>{{description}}</p>{{else}}{{#if description_md}}{{{markdown description_md}}}{{/if}}{{/if}}
        <pre class="mb-0" tabindex="0"><code {{#if language}}class="language-{{language}}"{{/if}}>{{contents}}</code></pre>
    {{/each}}
</div>
$template$),
('columns', $template$<div class="row row-cards d-flex align-items-stretch justify-content-center my-3">
    {{#each each_row}}
  <div class="col-sm-6 col-lg-{{default size 3}} d-flex">
    <div class="card card-md flex-fill d-flex flex-column">
    {{#if icon}}
        <div class="ribbon ribbon-top ribbon-bookmark bg-{{default icon_color 'green'}}">
            {{~icon_img icon~}}
        </div>
    {{/if}}
      <div class="card-body d-flex flex-column justify-content-between">
        <div>
          <div class="text-uppercase text-secondary font-weight-medium text-center">{{title}}</div>
          <div class="my-3 text-center"><span class="display-5 fw-bold text-{{value_color}}">{{value}}</span> {{#if small_text}}<small class="fs-6">{{small_text}}</small>{{/if}}</div> 
          <ul class="list-unstyled lh-lg">
            <li class="mb-3">{{description}} {{#if description_md}}<small>{{{markdown description_md}}}</small>{{/if}}</li> 
            {{#each item}}
            {{#if (eq (typeof this) 'string')}}
            <li><span class="text-indigo me-2">{{icon_img 'arrow-narrow-right'}}</span> {{this}}</li>
            {{/if}}
            {{#if (eq (typeof this) 'object')}}
            <li class="d-flex">
              <span class="{{#if color}}text-{{color}}{{/if}} me-{{#if icon}}2{{else}}5{{/if}}">{{~icon_img icon~}}</span>
              {{#if link}}
                <p><a href="{{link}}" class="text-decoration-none">{{description}}</a></p>
              {{else}}
                <p>{{description}}</p>
              {{/if}}
              {{#if description_md}}{{{markdown description_md}}}{{/if}}
            </li>
            {{/if}}
            {{/each}}
          </ul>
        </div>
        {{#if button_text}}
        <div class="text-center">
          <a href="{{link}}" {{#if target}}target="{{target}}"{{/if}} class="btn w-100 {{#if button_color}}btn-{{button_color}}{{/if}}">{{button_text}}</a> 
        </div>
        {{/if}}
      </div>
    </div>
  </div>
  {{/each}}
</div>$template$),
('csv', $template$<div class="my-2 {{class}}" {{#if id}}id="{{id}}"{{/if}}>
    <a href="data:text/csv;charset=UTF-8,
    {{~#if bom~}}
        %EF%BB%BF{{! Byte order mark for Excel }}
    {{~/if~}}
{{~#each each_row~}}
        {{~#if (eq @index 0)~}}{{! header }}
            {{~#each this~}}
                {{~url_encode (csv_escape @key ../../separator)~}}
                {{~#if (not @last)~}}
                    {{default ../../separator ","}}
                {{~/if~}}
            {{~/each~}}
        %0A{{! %0A = newline}}
        {{~/if~}}
        {{~#each this~}}
            {{~url_encode (csv_escape this ../../separator)~}}
            {{~#if (not @last)~}}
                {{default ../../separator ","}}
            {{~/if~}}
        {{~/each~}}
    %0A
{{~/each~}}
"
       download="{{default filename title}}.csv"
       class="btn btn-{{default color "primary"}}{{#if size}} btn-{{size}}{{/if}}">
        {{~icon_img (default icon "download")~}}
        {{default title "Download"}}
    </a>
</div>
$template$),
('datagrid', $template$<div class="card my-2 {{class}}" {{#if id}}id="{{id}}"{{/if}}>
    {{#if title}}
        <div class="card-header">
            {{#if image_url}}
                <img src="{{image_url}}" class="avatar avatar-lg me-2 rounded" width="32" height="32" alt="{{title}}" />
            {{/if}}
            {{#if icon}}
                <span class="avatar avatar-sm me-2">{{icon_img icon}}</span>
            {{/if}}
            <h2 class="card-title">
                {{~title~}}
                {{#if description}}
                    <small class="text-muted d-block">{{description}}</small>
                {{/if}}
                {{#if description_md}}
                    <small class="text-muted d-block remove-bottom-margin">{{{markdown description_md}}}</small>
                {{/if}}
            </h2>
        </div>
    {{/if}}
    <div class="card-body">
        <div class="datagrid">
            {{#each each_row}}
                <div class="datagrid-item" {{#if id}}id="{{id}}"{{/if}}>
                    <div class="datagrid-title">{{title}}</div>
                    <div class="datagrid-content {{#if active}}fw-bold{{/if}}">
                        {{~#if link}}
                            <a href="{{link}}"
                        {{~else~}}
                            <span
                        {{/if~}}
                        {{~#if tooltip}} data-bs-toggle="tooltip" data-bs-placement="top" title="{{tooltip}}"{{/if}}
                        >
                        {{#if color}}
                        <span class="status status-{{color}} h-auto rounded-3 {{#if active}}fw-bold{{/if}}">
                        {{/if}}
                        {{#if image_url}}
                            <img src="{{image_url}}" class="avatar avatar-xs me-1 rounded" width="32" height="32" alt="{{title}}" />
                        {{/if}}
                        {{#if icon}}
                            <span class="flex-shrink-0">{{~icon_img icon~}}</span>
                        {{/if}}
                        {{#if description}}
                            {{description}}
                        {{else if (eq description "")}}
                        {{else if icon}}
                        {{else if image_url}}
                        {{else}}
                            –
                        {{/if}}
                        {{#if color}}
                        </span>
                        {{/if}}
                        {{~#if link~}}
                            </a>
                        {{~else~}}
                            </span>
                        {{~/if~}}
                        {{#if footer}}
                            <small class="text-muted d-block">{{footer}}</small>
                        {{/if}}
                    </div>
                </div>
            {{/each}}
        </div>
    </div>
</div>
$template$),
('debug', $template$<h2>Debug output</h2>
<pre><code class="language-json">{{stringify this}}
{{#each each_row}}{{stringify this}}
{{/each}}
</code></pre>$template$),
('default', $template${{#each each_row}}
    {{#if tag}}
        <{{{tag}}}>
        {{~#each (entries this)~}}
            {{#unless (eq key "tag")}}
                {{~value~}}
            {{/unless}}
        {{~/each~}}
        </{{{tag}}}>
    {{else}}
        <p>
            {{~#each (entries this)}}
                {{value}}
            {{/each~}}
        </p>
    {{/if}}
{{/each}}$template$),
('divider', $template${{#if contents}}
    <div class="
        hr-text 
        {{~#if position}} hr-text-{{position}}{{/if}}
        {{~#if color}} text-{{color}} {{/if~}}
        {{~#if bold}} fw-bold {{/if~}}
        {{~#if italics}} fst-italic {{/if~}}
        {{~#if underline}} text-decoration-underline {{/if~}}
        {{~#if size}} fs-{{minus 7 size}} {{/if~}}
        {{~#if class}} {{class}}{{/if~}}
    ">
        {{#if link}}
            <a
                href="{{link}}"
                class="{{#if color}} text-{{color}} {{/if}}"
            >
                {{contents}}
            </a>
        {{else}}
            {{contents}}
        {{/if}}
    </div>
{{else}}
    <hr class="{{class}}" />
{{/if}}
$template$),
('empty_state', $template$<div class="empty{{#if class}} {{class}}{{/if}}"{{#if id}} id="{{id}}"{{/if}}>
  {{#if header}}
    <div class="empty-header">{{header}}</div>
  {{else}}
    {{#if icon}}
      <div class="empty-icon">
        <span>{{icon_img icon }}</span>
      </div>
    {{else}}
      {{#if image}}
        <div class="empty-img"><img src="{{image}}" height="128" alt="{{image}}"/></div>
      {{/if}}
    {{/if}}
  {{/if}}
  <p class="empty-title">{{title}}</p>
  <div class="empty-subtitle text-secondary remove-bottom-margin">
    {{~#if description}}<p>{{description}}</p>{{/if~}}
    {{~#if description_md~}}
      {{{markdown description_md}}}
    {{~/if~}}
  </div>

  <div class="empty-action">
    <a href="{{link}}" class="btn btn-primary">
      <span class="me-1">{{icon_img link_icon}}</span>
      {{link_text}}
    </a>
  </div>
</div>
$template$),
('error', $template$<div class="alert alert-danger mt-2" role="alert">
    <div class="alert-icon">
        {{icon_img 'alert-hexagon'}}
    </div>
    <div class="overflow-auto w-100">
        <h4 class="alert-title">
            {{#if query_number}}
            Error in query number <strong>{{query_number}}</strong>
            {{else}}
            An error occurred
            {{/if}}
        </h4>
        <div class="text-muted">
            <p>We are sorry, but an error occurred while generating this page. You should contact the site's
                administrator.</p>
            {{~#if description~}}
            <pre class="mt-2"><code class="sqlpage-error-description">{{description}}</code></pre>
            {{~/if~}}
            {{#if backtrace}}
            <details class="mt-2" open>
                <summary>Backtrace</summary>
                {{~#each backtrace~}}
                <pre class="fs-6 mt-1 p-1 my-1"><code>{{this}}</code></pre>
                {{~/each~}}
            </details>
            {{/if}}
            {{#if note}}
            <p class="fs-6 mt-1 p-1 my-1"><strong>Note:</strong> {{note}}</p>
            {{/if}}
        </div>
    </div>
</div>$template$),
('facet', $template$<nav {{#if id}}id="{{id}}"{{/if}} aria-label="{{default description 'facets'}}" class="my-1 {{class}}">
{{#if (not (default ../compact false))}}
    <div class="d-flex flex-wrap gap-2{{#if (default center true)}} justify-content-center{{/if}}">
        {{#if description}}<span class="fw-bold">{{description}}:</span>{{/if}}
        {{#if all_link}}<a {{#if all_active}}class="fw-bold" aria-current="page"{{/if}} href="{{all_link}}">{{default all_title 'ALL'}}</a>{{/if}}
{{else}}
    <div class="d-flex align-items-center gap-2 {{#if (default center true)}} justify-content-center{{/if}}">
    {{#if description}}<span class="fw-bold">{{description}}:</span>{{/if}}
    <div class="dropdown d-inline-block">
        <button class="btn btn-primary dropdown-toggle" type="button" data-bs-toggle="dropdown" aria-expanded="false">
            {{default selected_facet (default dropdown_title (default description "Choose facet"))}}
        </button>
        <div class="dropdown-menu">
            {{#if all_link}}
                <a class="dropdown-item{{#if all_active}} active{{/if}}" {{#if all_active}}aria-current="page"{{/if}} href="{{all_link}}">{{default all_title 'ALL'}}</a>
                <div class="dropdown-divider"></div>
            {{/if}}
{{/if}}
{{#each each_row}}
    {{#if (not (default ../compact false))}}
        {{#if (gt @index 0)}}<span aria-hidden="true">|</span>{{else}}{{#if ../all_link}}<span aria-hidden="true">|</span>{{/if}}{{/if}}<a {{#if active}}class="fw-bold" aria-current="page"{{/if}} href="{{link}}">{{title}}</a>
    {{else}}
        <a class="dropdown-item{{#if active}} active{{/if}}" {{#if active}}aria-current="page"{{/if}} href="{{link}}">{{title}}</a>
    {{/if}}
{{/each}}
</div>{{#if (default ../compact false)}}</div></div>{{/if}}
</nav>
$template$),
('foldable', $template$<div class="accordion mb-4 {{class}}" {{#if id}}id="{{id}}"{{/if}}>
    {{#each each_row}}
    <div class="accordion-item {{class}}" {{#if id}}id="{{id}}"{{/if}}>
        <h2 class="accordion-header" id="heading-{{@../component_index}}-{{@index}}">
            <button class="accordion-button {{#if (not expanded)}}collapsed{{/if}}" type="button" data-bs-toggle="collapse"
                data-bs-target="#collapse-{{@../component_index}}-{{@index}}" aria-controls="collapse-{{@../component_index}}-{{@index}}">
                {{~#if title~}}
                    {{title}}
                {{~else~}}
                    {{@index}}
                {{/if}}
            </button>
        </h2>
        <div id="collapse-{{@../component_index}}-{{@index}}" class="accordion-collapse collapse {{#if expanded}}show{{/if}}"
            aria-labelledby="heading-{{@../component_index}}-{{@index}}"
            data-bs-parent="#{{default id 'accordion_default'}}"
        >
            <div class="accordion-body">
                {{~#if description~}}
                    <p>{{description}}</p>
                {{/if}}
                {{~#if description_md~}}
                    {{{markdown description_md}}}
                {{/if}}
            </div>
        </div>
    </div>
    {{/each}}
</div>$template$),
('form', $template$<form 
    {{#if id}}id="{{id}}"{{/if}}
    class="mt-3 mb-1 {{class}}"
    method="{{default method "post"}}"
    {{#if enctype}}enctype="{{enctype}}"{{/if}}
    {{#if action}}action="{{action}}"
    {{else}}
    {{#if id}}action="#{{id}}"{{/if}}
    {{/if}}
    {{#if auto_submit}}data-auto-submit{{/if}}
>
    <fieldset class="form-fieldset {{#if (or (and (ne validate '') (not auto_submit)) reset)}}mb-1{{else}}mb-0{{/if}}">
        {{#if title}}
            <h2 class="text-center mb-0">{{title}}</h2>
        {{/if}}
        <div class="row">
            {{#each each_row}}
            {{#if (eq type "header")}}
                <h3 class="text-center mt-2 mb-1"{{#if id}} id="{{id}}"{{/if}}>{{label}}</h3>
            {{else}}
            {{#if (or (eq type "radio") (eq type "checkbox"))}}
                <div class="form-selectgroup form-selectgroup-boxes d-flex flex-column mx-0 my-1 col-md-{{default width 12}}">
                    <label class="form-selectgroup-item flex-fill mx-0">
                        <input type="{{type}}" {{#if id}}id="{{id}}" {{/if}}name="{{name}}" value="{{value}}" {{#if required}}required{{/if}} {{#if checked}}checked{{/if}} class="form-selectgroup-input">
                        <div class="form-selectgroup-label d-flex align-items-center p-3">
                            <div class="me-3">
                                <span class="form-selectgroup-check"></span>
                            </div>
                            <div>
                                {{default label value}}
                                {{~#if required}}
                                    <span class="text-danger ms-1" aria-label="required" title="required">*</span>
                                {{/if}}
                                {{#if description}}
                                    <small class="form-hint mt-0">{{description}}</small>
                                {{/if}}
                                {{#if description_md}}
                                    <small class="form-hint mt-0">{{{markdown description_md}}}</small>
                                {{/if}}
                            </div>
                        </div>
                    </label>
                </div>
            {{else}}
            {{~#if (eq type "switch")}}
                <div class="form-selectgroup form-selectgroup-boxes d-flex flex-column mx-0 my-1 col-md-{{default width 12}}">
                    <label class="form-check form-switch">
                        <input class="form-check-input" type="checkbox" {{#if id}}id="{{id}}" {{/if}}name="{{name}}" value="{{value}}"{{#if required}} required{{/if}}{{#if checked}} checked{{/if}}{{#if disabled}} disabled{{/if~}}/>
                        <span class="form-check-label">
                                {{default label value}}
                                {{~#if required}}
                                    <span class="text-danger ms-1" aria-label="required" title="required">*</span>
                                {{/if}}
                                {{#if description}}
                                    <small class="form-hint mt-0">{{description}}</small>
                                {{/if}}
                                {{#if description_md}}
                                    <small class="form-hint mt-0">{{{markdown description_md}}}</small>
                                {{/if}}
                        </span>
                    </label>
                </div>
            {{else}}
            {{~#if (eq type "hidden")}}
                <input type="hidden" name="{{name}}" {{#if id}}id="{{id}}" {{/if}}value="{{value}}">
            {{else}}
                <label class="form-label mb-2 col-md-{{default width 12}}">
                    {{~default label name~}}
                    {{~#if required}}
                        <span class="text-danger ms-1" aria-label="required" title="required">*</span>
                        {{/if}}
                    {{~#if (eq type 'textarea')~}}
                        <textarea
                            name="{{name}}"
                            class="form-control {{class}}"
                            placeholder="{{placeholder}}"
                            rows="{{default rows 3}}"
                            {{#if id}}id="{{id}}" {{/if~}}
                            {{~#if value includeZero=true}}value="{{value}}" {{/if~}}
                            {{~#if minlength}}minlength="{{minlength}}" {{/if~}}
                            {{~#if maxlength}}maxlength="{{maxlength}}" {{/if~}}
                            {{~#if required}}required="required" {{/if~}}
                            {{~#if autofocus}}autofocus {{/if~}}
                            {{~#if disabled}}disabled {{/if~}}
                            {{~#if readonly}}readonly {{/if~}}
                        >
                        {{~#if value includeZero=true}}{{value}}{{/if~}}
                        </textarea>
                    {{~else~}}{{#if (eq type 'select')~}}
                        <div class="input-group">
                            {{#if prefix_icon}}<span class="input-group-text">{{icon_img prefix_icon}}</span>{{/if}}
                            {{#if prefix}}<span class="input-group-text">{{prefix}}</span>{{/if}}
                            <select name="{{name}}"  class="form-select {{class}}"
                                {{~#if id}} id="{{id}}" {{/if~}}
                                {{~#if required}} required="required" {{/if~}}
                                {{~#if autofocus}} autofocus {{/if~}}
                                {{~#if disabled}}disabled {{/if~}}
                                {{~#if multiple}} multiple {{/if~}}
                                {{~#if (or dropdown searchable options_source)}} 
                                    data-pre-init="select-dropdown"
                                    data-sqlpage-js="{{static_path 'tomselect.js'}}"
                                {{/if~}}
                                {{~#if options_source}} data-options_source="{{options_source}}" {{/if~}}
                                {{~#if placeholder}} placeholder="{{placeholder}}" {{/if~}}
                                {{~#if create_new}} data-create_new={{create_new}} {{/if~}}
                                {{~#if create_new_text}} data-create_new_text="{{create_new_text}}" {{/if~}}
                                {{~#if no_results_text}} data-no_results_text="{{no_results_text}}" {{/if~}}
                                >
                                {{#if empty_option}}<option value="">{{empty_option}}</option>{{/if}}
                                {{#each (parse_json options)}}
                                    <option value="{{value}}" {{#if (or (loose_eq ../value value) selected)}}selected{{/if}}>{{label}}</option>
                                {{/each}}
                            </select>
                            {{#if suffix}}<span class="input-group-text">{{suffix}}</span>{{/if}}
                        </div>
                    {{else}}
                        <div class="input-group">
                            {{#if prefix_icon}}<span class="input-group-text">{{icon_img prefix_icon}}</span>{{/if}}
                            {{#if prefix}}<span class="input-group-text">{{prefix}}</span>{{/if}}
                            <input name="{{name}}" class="form-control {{class}}" 
                                {{~#if id}} id="{{id}}" {{/if~}}
                                {{~#if type}} type="{{type}}" {{/if~}}
                                {{~#if placeholder includeZero=true}} placeholder="{{placeholder}}" {{/if~}}
                                {{~#if value includeZero=true}} value="{{value}}" {{/if~}}
                                {{~#if (or max (eq max 0))}} max="{{max}}" {{/if~}}
                                {{~#if (or min (eq min 0))}} min="{{min}}" {{/if~}}
                                {{~#if step}} step="{{step}}" {{/if~}}
                                {{~#if minlength}} minlength="{{minlength}}" {{/if~}}
                                {{~#if maxlength}} maxlength="{{maxlength}}" {{/if~}}
                                {{~#if pattern}} pattern="{{pattern}}" {{/if~}}
                                {{~#if required}} required="required" {{/if~}}
                                {{~#if (or (eq autocomplete false) (eq autocomplete 0))}}autocomplete="off" {{/if~}}
                                {{~#if (or (eq autocomplete true) (eq autocomplete 1))}}autocomplete="on" {{/if~}}
                                {{~#if (gt (len autocomplete) 1)}}autocomplete="{{autocomplete}}" {{/if~}}
                                {{~#if formaction}}formaction="{{formaction}}" {{/if~}}
                                {{~#if formenctype}}formenctype="{{formenctype}}" {{/if~}}
                                {{~#if formmethod}}formmethod="{{formmethod}}" {{/if~}}
                                {{~#if formnovalidate}}formnovalidate="{{formnovalidate}}" {{/if~}}
                                {{~#if formtarget}}formtarget="{{formtarget}}" {{/if~}}
                                {{~#if list}}list="{{list}}" {{/if~}}
                                {{~#if multiple}}multiple="{{multiple}}" {{/if~}}
                                {{~#if accept}}accept="{{accept}}" {{/if~}}
                                {{~#if autofocus}}autofocus {{/if~}}
                                {{~#if disabled}}disabled {{/if~}}
                                {{~#if readonly}}readonly {{/if~}}
                                {{~#if (eq type "file")}}
                                    data-max-size="{{app_config "max_uploaded_file_size"}}"
                                {{/if~}}
                            />
                            {{#if suffix}}<span class="input-group-text">{{suffix}}</span>{{/if}}
                        </div>
                    {{/if}}
                    {{/if}}
                    {{~#if description~}}
                        <small class="form-hint mt-0">{{description}}</small>
                    {{~/if~}}
                    {{~#if description_md~}}
                        <small class="form-hint mt-0">{{{markdown description_md}}}</small>
                    {{~/if~}}
                </label>
            {{~/if~}}
            {{/if}}
            {{/if}}
            {{/if}}
            {{#if (eq type "file")}}
                <!-- Change the form encoding type if this is a file input-->
                {{#delay}}formenctype="multipart/form-data"{{/delay}}
            {{/if}}
        {{/each}}
        </div>
        {{#if (and (ne validate '') (not auto_submit))}}
            <button class="btn
            btn-{{default validate_color "primary"}}
            {{#if validate_shape}} btn-{{validate_shape}} {{/if}}
            {{#if validate_outline}} btn-outline-{{validate_outline}} {{/if}}
            {{#if validate_size}} btn-{{validate_size}} {{/if}}"
            {{flush_delayed}}
            type="submit">
            {{~#if validate_icon~}}
                <span {{~#if (not narrow)}} class="me-1"{{/if}}>{{~icon_img validate_icon~}}</span>
            {{~/if~}}
            <span>{{#if validate}}{{validate}}{{else}}Submit Query{{/if}}</span>
            </button>

        {{/if}}
        {{#if reset}}
            <button class="btn
            {{#if reset_color}} btn-{{reset_color}} {{/if}}
            {{#if reset_shape}} btn-{{reset_shape}} {{/if}}
            {{#if reset_outline}} btn-outline-{{reset_outline}} {{/if}}
            {{#if reset_size}} btn-{{reset_size}} {{/if}}"
            type="reset">
            {{~#if reset_icon~}}
                <span {{~#if (not narrow)}} class="me-1"{{/if}}>{{~icon_img reset_icon~}}</span>
            {{~/if~}}
            <span>{{reset}}</span>
            </button>
        {{/if}}
    </fieldset>
</form>
$template$),
('hero', $template$<header class="row align-items-center{{#if reverse}} flex-column-reverse flex-lg-row-reverse{{/if}}" {{#if id}} id="{{id}}"{{/if}}>
  <div class="hero-title col text-center">
    <h1 class="lh-lg" style="font-size: 3rem">{{title}}</h1>
    <div class="fs-1 mx-5 text-muted">
      {{~description~}}
      {{~#if description_md~}}
        {{{markdown description_md}}}
      {{~/if~}}
    </div>
    {{#if link}}
      <a href="{{link}}" class="btn btn-primary mb-3 mt-2 text-wrap">{{default link_text "Go"}}</a>
    {{/if}}
  </div>
  {{#if image}}
    <img src="{{image}}" alt="{{title}}" class="hero-image img-fluid col-lg-6" />
  {{/if}}
  {{#if video}}
    <video src="{{video}}" alt="{{title}}" class="hero-image img-fluid col-lg-6"
      {{~#if loop}} loop{{/if~}}
      {{~#if muted}} muted{{/if~}}
      {{~#if nocontrols}} autoplay
      {{~else}} controls
        {{~#if autoplay}} autoplay{{/if~}}
      {{~/if~}}
      {{~#if poster}} preload="none" poster="{{poster}}"{{/if~}}>
    </video>
  {{/if}}
</header>

<hr />

<div class="row justify-content-center mt-2">
  {{~#each each_row~}}
  <div class="col-lg-6 col-xxl-4 mb-4">
    <div class="card border-0 h-100">
      <div class="card-body text-center p-4 p-lg-5 pt-0 pt-lg-0">
        {{#if icon}}
        <div style="margin-top: -1.5rem;" class="badge bg-{{default color 'success'}} text-{{default color 'success'}}-fg fs-1 mb-4 p-2">
          {{~icon_img icon 30~}}
        </div>
        {{/if}}
        <h2>
          {{#if link}}
          <a href="{{link}}">
          {{/if}}
            {{title}}
          {{#if link}}
          </a>
          {{/if}}
        </h2>
        <div class="mb-0">
          {{~description~}}
          {{~#if description_md~}}
            {{{markdown description_md}}}
          {{~/if~}}
        </div>
      </div>
    </div>
  </div>
  {{~/each~}}
</div>
$template$),
('html', $template${{{~html~}}}
{{~#each each_row~}}
    {{{~html~}}}
    {{~text~}}
    {{{~post_html~}}}
{{~/each~}}
$template$),
('list', $template$<div class="card my-2 {{class}}" {{#if id}}id="{{id}}"{{/if}}>
    {{#if title}}
        <div class="card-header {{#if compact}}py-2{{/if}}">
            <h2 class="card-title">{{title}}</h2>
        </div>
    {{/if}}
    <div class="list-group list-group-flush list-group-hoverable">
        {{#each each_row}}
        <div {{#if id}}id="{{id}}"{{/if}}
            class="list-group-item list-group-item-action p-0 {{#if active}}active{{/if}} {{class}}">
            <div class="row align-items-center m-0">
                {{#if link}}<a href="{{link}}"
                {{~else}}<div {{/if}}
                    class="col row align-items-center text-decoration-none text-body m-0 {{#if ../compact}}p-1{{else}}p-3{{/if}}">
                    {{#if color}}
                        <div class="col-auto"><span class="badge bg-{{color}}"></span></div>
                    {{/if}}
                    {{#if icon}}
                        <div class="col-auto fs-2">
                            {{~icon_img icon~}}
                        </div>
                    {{/if}}
                    {{#if image_url}}
                        <div class="col-auto">
                            <img src="{{image_url}}" class="avatar avatar-md rounded" width="45" height="45" alt="{{title}}" />
                        </div>
                    {{/if}}
                    <div class="col {{#if ../wrap}}text-wrap{{else}}text-truncate{{/if}}">
                        {{title}}
                        {{~#if (or description description_md)~}}
                        <div class="text-muted text-truncate{{#if ../compact}} mt-n1{{/if}}{{#if ../wrap}} text-wrap{{/if}}">
                            {{~description~}}
                            {{~#if description_md~}}
                                <div style="margin-bottom: -1rem">{{{markdown description_md}}}</div>
                            {{~/if~}}
                        </div>
                        {{~/if~}}
                    </div>

                {{#if link}}
                    </a>
                {{else}}
                    </div>
                {{/if}}
                {{#if view_link}}
                    <a href="{{view_link}}" class="link-secondary col-auto" title="View">
                        {{~icon_img 'eye'~}}
                    </a>
                {{/if}}

                {{#if delete_link}}
                    <form method="POST" action="{{delete_link}}" class="col-auto m-0 p-0">
                        <button type="submit" class="btn btn-link link-secondary p-0 border-0 bg-transparent" title="Delete">
                            {{~icon_img 'trash'~}}
                        </button>
                    </form>
                {{/if}}

                {{#if edit_link}}
                    <a href="{{edit_link}}" class="link-secondary col-auto" title="Edit">
                        {{~icon_img 'edit'~}}
                    </a>
                {{/if}}
            </div>
        </div>
        {{/each}}
        {{#if (not each_row)}}
            <a href="{{default empty_link '#'}}" class="list-group-item list-group-item-action">
                <div class="row align-items-center">
                    <div class="col {{#if ../wrap}}text-wrap{{else}}text-truncate{{/if}}">
                        {{default empty_title 'No item'}}
                        <div class="text-muted text-truncate{{#if ../compact}} mt-n1{{/if}}{{#if ../wrap}} text-wrap{{/if}}">
                            {{~empty_description~}}
                            {{~#if empty_description_md~}}
                                <div style="margin-bottom: -1rem">{{{markdown empty_description_md}}}</div>
                            {{~/if~}}
                        </div>
                    </div>
                </div>
            </a>
        {{/if}}
    </div>
</div>
$template$),
('login', $template$<div class="container" {{class}}>
    <div class="row d-flex justify-content-center">
        <div class="col-md-6">
            <form 
                {{#if id}}id="{{id}}"{{/if}}
                class="mt-3 mb-1" 
                method="post" 
                {{#if enctype}}enctype="{{enctype}}"{{/if}}
                {{#if action}}
                    action="{{action}}"
                {{else}}
                    {{#if id}}action="#{{id}}"{{/if}}
                {{/if}}
            >
                {{#if image}}
                    <div class="form-group d-flex justify-content-center align-items-center mb-2">
                        <img src="{{image}}" alt="{{image_alt}}"/>
                    </div>
                {{/if}}
                {{#if title}}
                    <h1 class="text-center mb-3">{{title}}</h1>
                {{/if}}
                {{#if (or error_message error_message_md)}}
                    <div class="alert alert-danger mb-3" role="alert">
                        <div class="alert-icon">
                            {{icon_img 'alert-circle'}}
                        </div>
                        <div class="overflow-auto w-100 remove-bottom-margin">
                            {{~error_message~}}
                            {{{~markdown error_message_md~}}}
                        </div>
                    </div>
                {{/if}}
                <label class="form-label" for="login-{{@component_index}}-username">{{username}}</label>
                <div class="input-icon mb-3">
                    <span class="input-icon-addon">{{icon_img (default username_icon 'user-circle')}}</span>
                    <input type="text" name="username" id="login-{{@component_index}}-username" value="" class="form-control" placeholder="{{username}}" required="required" {{#if (default autofocus true)}}autofocus{{/if}} autocomplete="username"/>
                </div>
                <label class="form-label" for="login-{{@component_index}}-password">{{password}}
                    {{#if forgot_password_text}}
                        <span class="form-label-description"><a href="{{forgot_password_link}}">{{forgot_password_text}}</a></span> 
                    {{/if}}
                </label>
                <div class="input-icon mb-3">
                    <span class="input-icon-addon">{{~icon_img (default password_icon 'key')~}}</span>
                    <input type="password" name="password" id="login-{{@component_index}}-password" value="" class="form-control" placeholder="{{password}}" required="required" autocomplete="current-password" />
                </div>
                {{#if remember_me_text}}
                    <label class="form-check">
                        <input class="form-check-input" id="login-{{@component_index}}-remember" name="remember" type="checkbox" />
                        <span class="form-check-label">{{remember_me_text}}</span>
                    </label>   
                {{/if}}
                <div class="form-group d-flex justify-content-center align-items-center">
                    <input 
                        class="btn
                        btn-{{default validate_color "primary"}}
                        {{#if validate_shape}} btn-{{validate_shape}} {{/if}}
                        {{#if validate_outline}} btn-outline-{{validate_outline}} {{/if}}
                        {{#if validate_size}} btn-{{validate_size}} {{/if}}"
                        type="submit" 
                        name="submit"
                        value="{{default validate 'Login'}}"/>
                </div>
                {{#if (or footer footer_md)}}
                    <hr>
                    <div class="text-center mb-0">
                        <small class="form-hint mt-0">
                            {{#if footer}} 
                                {{footer}}
                            {{else}}
                                {{#if footer_md}}
                                    {{{markdown footer_md}}}
                                {{/if}}
                            {{/if}}
                        </small>
                    </div>
                {{/if}}
            </form>
        </div>
    </div>
</div>
$template$),
('map', $template$<div class="card my-3 {{class}}" {{#if id}}id="{{id}}"{{/if}}>
  <div class="card-body">
    <h3 class="card-title">{{title}}</h3>
    <div
      class="leaflet"
      style="height: {{default height 350}}px;"
      {{~#if latitude includeZero=true}} data-center="{{latitude}},{{longitude}}"{{/if}}
      data-zoom="{{default zoom 5}}"
      data-attribution="{{default attribution '© OpenStreetMap'}}"
      {{~#if (ne tile_source false)}} data-tile_source="{{default tile_source 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png'}}"{{/if}}
      data-max_zoom="{{default max_zoom 18}}"
      data-pre-init="map"
    >
      <div class="d-flex justify-content-center h-100 align-items-center">
        <div
          class="spinner-border"
          role="status"
          style="width: 3rem; height: 3rem;"
        >
          <span class="visually-hidden">Loading map...</span>
        </div>
        <div class="d-none" hidden>
          {{~#each each_row~}}
            <div class="marker"
              {{~#if latitude includeZero=true}} data-coords="{{latitude}},{{longitude}}"{{/if}}
              {{~#if color}} data-color="{{color}}"{{/if}}
              {{~#if size}} data-size="{{size}}"{{/if}}
              {{~#if link}} data-link="{{link}}"{{/if}}
              {{~#if geojson}} data-geojson="
                  {{~#if (eq (typeof geojson) 'string')}}{{geojson}}
                  {{~else~}}{{stringify geojson}}
                  {{~/if~}}
              "{{/if~}}
            >
              <h3>
                {{~#if icon~}}
                    <span class="mapicon">{{~icon_img icon size~}}</span>
                {{~/if~}}
                {{~#if link~}}
                  <a href="{{link}}">{{title}}</a>
                {{~else~}}
                  {{title}}
                {{~/if~}}
              </h3>
              <div class="description">
                {{~#if description}}<p>{{description}}</p>{{/if~}}
                {{~#if description_md~}}
                  {{{markdown description_md}}}
                {{~/if~}}
              </div>
            </div>
          {{~/each~}}
        </div>
      </div>
    </div>
  </div>
</div>
$template$),
('modal', $template$<div class="modal {{~#if class}} {{class}}{{/if~}}"
    id="{{id}}"
    tabindex="-1"
    aria-hidden="false"
    aria-labelledby="{{id}}-title">
    <div role="document" class="modal-dialog {{#if small}} modal-sm{{/if}}{{#if large}} modal-lg{{/if}}{{#if scrollable}} modal-dialog-scrollable{{/if}}">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="{{id}}-title">{{title}}</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="{{default (default close_label close) "close"}}"></button>
            </div>
            <div class="modal-body">
                <div class="card bg-transparent border-0{{#if height}} overflow-auto{{/if}}"
                    {{~#if height}} style="height: {{height}}px"{{/if~}}
                    {{~#if (and embed (ne embed_mode "iframe"))}} data-pre-init="embed" data-embed="{{embed}}"{{/if ~}}
                >
                    <div class="card-body p-0">
                        <div class="card-content remove-bottom-margin"{{#if (and embed (ne embed_mode "iframe"))}} data-embed-content{{/if}}></div>
                        {{~#if embed ~}}
                            {{~#if (eq embed_mode "iframe")}}
                                <iframe src="{{embed}}" 
                                    width="100%"
                                    {{~#if height}} height="{{height}}"{{/if~}}
                                    {{~#if allow}} allow="{{allow}}"{{/if~}}
                                    {{~#if sandbox}} sandbox="{{sandbox}}"{{/if~}}
                                    {{~#if style}} style="{{style}}"{{/if~}}
                                >
                                </iframe>
                            {{~else~}}
                                <div class="d-flex justify-content-center h-100 align-items-center card-loading-placeholder" data-embed-loading>
                                    <div class="spinner-border" role="status" style="width: 3rem; height: 3rem;">
                                        <span class="visually-hidden">Loading...</span>
                                    </div>
                                </div>
                            {{~/if~}}   
                        {{~/if~}}
                        {{~#each each_row~}}
                            <p>
                                {{~#if contents_md~}}
                                    {{{markdown contents_md}}}
                                {{else}}
                                    {{~contents~}}
                                {{~/if~}}
                            </p>
                        {{~/each~}}
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                {{#if (or close_label close)}}<button type="button" class="btn me-primary" data-bs-dismiss="modal">{{default close_label close}}</button>{{/if}}
            </div>
        </div>
    </div>
</div>
$template$),
('pagination', $template$<div class="container {{class}}" {{#if id}}id="{{id}}"{{/if}}>
    <div class="p-3 d-flex align-items-center flex-column">
        <ul class="pagination{{#if outline}} pagination-outline{{/if}}{{#if circle}} pagination-circle{{/if}}">
            {{#if first_link}}
                <li class="page-item{{#if first_disabled}} disabled{{/if}}">
                    {{#if first_title}}
                        <a class="page-link page-text" href="{{first_link}}" {{#if first_disabled}}tabindex="-1" aria-disabled="true"{{/if}}>{{first_title}}</a>
                    {{else}}
                        <a class="page-link" href="{{first_link}}" {{#if first_disabled}}tabindex="-1" aria-disabled="true"{{/if}}><span class="visually-hidden">First page</span>{{icon_img 'chevrons-left' 19}}</a>
                    {{/if}}
                </li>
            {{/if}}
            {{#if previous_link}}
                <li class="page-item{{#if previous_disabled}} disabled{{/if}}">
                    {{#if previous_title}}
                        <a class="page-link page-text" href="{{previous_link}}" {{#if previous_disabled}}tabindex="-1" aria-disabled="true"{{/if}}>{{previous_title}}</a>
                    {{else}}
                        <a class="page-link " href="{{previous_link}}" {{#if previous_disabled}}tabindex="-1" aria-disabled="true"{{/if}}><span class="visually-hidden">Previous page</span>{{icon_img 'chevron-left' 19}}</a>
                    {{/if}}
                </li>
            {{/if}}
            {{~#each each_row~}}
            <li class="page-item{{#if active}} active{{/if}}">
                {{#if offset}}
                    <span class="page-link disabled">&hellip;</span>
                {{else}}
                    <a class="page-link" href="{{default link '#'}}"{{#if active}} aria-current="page"{{/if}}>{{contents}}</a>
                {{/if}}
            </li>
            {{~/each~}}
            {{#if next_link}}
                <li class="page-item{{#if next_disabled}} disabled{{/if}}">
                    {{#if next_title}}
                        <a class="page-link page-text" href="{{next_link}}" {{#if next_disabled}}tabindex="-1" aria-disabled="true"{{/if}}>{{next_title}}</a>
                    {{else}}
                        <a class="page-link" href="{{next_link}}" {{#if next_disabled}}tabindex="-1" aria-disabled="true"{{/if}}><span class="visually-hidden">Next page</span>{{icon_img 'chevron-right' 19}}</a>
                    {{/if}}
                </li>
            {{/if}}
            {{#if last_link}}
                <li class="page-item{{#if last_disabled}} disabled{{/if}}">
                    {{#if last_title}}
                        <a class="page-link page-text" href="{{last_link}}" {{#if last_disabled}}tabindex="-1" aria-disabled="true"{{/if}}>{{last_title}}</a>
                    {{else}}
                        <a class="page-link" href="{{last_link}}" {{#if last_disabled}}tabindex="-1" aria-disabled="true"{{/if}}><span class="visually-hidden">Last page</span>{{icon_img 'chevrons-right' 19}}</a>
                    {{/if}}
                </li>
            {{/if}}
        </ul>
    </div>
</div>
$template$),
('rss', $template$<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0"
    xmlns:itunes="http://www.itunes.com/dtds/podcast-1.0.dtd"
    xmlns:podcast="https://podcastindex.org/namespace/1.0"
    xmlns:atom="http://www.w3.org/2005/Atom"
    xmlns:content="http://purl.org/rss/1.0/modules/content/">
    <channel>
        <title>{{title}}</title>
        <link>{{link}}</link>
        <description>{{description}}</description>
        {{~#if language}}<language>{{language}}</language>{{/if}}
        {{~#if category}}<itunes:category text="{{category}}">{{sub_category}}</itunes:category>{{/if}}
        <itunes:explicit>{{#if explicit}}true{{else}}false{{/if}}</itunes:explicit>
        {{~#if image_url}}<itunes:image href="{{image_url}}" />{{/if}}
        {{~#if author}}<itunes:author>{{author}}</itunes:author>{{/if}}
        {{~#if copyright}}<copyright>{{copyright}}</copyright>{{/if}}
        {{~#if funding_url}}<podcast:funding url="{{funding_url}}">{{funding_text}}</podcast:funding>{{/if}}
        {{~#if type}}<itunes:type>{{type}}</itunes:type>{{/if}}
        {{~#if complete}}<itunes:complete>yes</itunes:complete>{{/if}}
        {{~#if locked}}<podcast:locked>yes</podcast:locked>{{/if}}
        {{~#if guid}}<podcast:guid>{{guid}}</podcast:guid>{{/if}}
        {{~#if self_link}}<atom:link href="{{self_link}}" rel="self" type="application/rss+xml" />{{/if}}
        {{#each each_row}}
        <item>
            <title>{{title}}</title>
            <link>{{link}}</link>
            <description>{{description}}</description>
            {{~#if date}}<pubDate>{{rfc2822_date date}}</pubDate>{{/if}}
            {{~#if enclosure_url}}<enclosure length="{{enclosure_length}}" type="{{enclosure_type}}" url="{{enclosure_url}}" />{{/if}}
            {{~#if guid}}<guid isPermaLink="false">{{guid}}</guid>{{/if}}
            {{~#if episode}}<itunes:episode>{{episode}}</itunes:episode>{{/if}}
            {{~#if season}}<itunes:season>{{season}}</itunes:season>{{/if}}
            {{~#if episode_type}}<itunes:episodeType>{{episode_type}}</itunes:episodeType>{{/if}}
            {{~#if block}}<itunes:block>yes</itunes:block>{{/if}}
            {{~#if (not (eq explicit NULL))}}<itunes:explicit>{{#if explicit}}true{{else}}false{{/if}}</itunes:explicit>{{/if}}
            {{~#if image_url}}<itunes:image href="{{image_url}}" />{{/if}}
            {{~#if duration}}<itunes:duration>{{duration}}</itunes:duration>{{/if}}
            {{~#if transcript_url}}<podcast:transcript url="{{transcript_url}}" type="{{transcript_type}}" />{{/if}}
        </item>
        {{/each}}
    </channel>
</rss>
$template$),
('shell-empty', $template${{{~html~}}}
{{{~contents~}}}
{{~{body}~}}
$template$),
('shell', $template$<!DOCTYPE html>
<html
    lang="{{language}}"
    style="font-size: {{default font_size 18}}px"
    {{#if class}}class="{{class}}" {{/if}}
    {{~#if rtl}}dir="rtl" {{/if~}}
>
<head>
    <meta charset="utf-8" />
    <title>{{default title "SQLPage"}}</title>
    <link rel="icon" href="{{#if favicon}}{{favicon}}{{else}}{{static_path 'favicon.svg'}}{{/if}}">
    {{#if manifest}}
        <link rel="manifest" href="{{manifest}}">
    {{/if}}
    <link rel="stylesheet" href="{{static_path 'sqlpage.css'}}">
    {{#each (to_array css)}}
        {{#if this}}
            <link rel="stylesheet" href="{{this}}">
        {{/if}}
    {{/each}}

    {{#if font}}
        {{#if (starts_with font "/")}}
            <style>
                @font-face {
                    font-family: 'LocalFont';
                    src: url('{{font}}') format('woff2');
                    font-weight: normal;
                    font-style: normal;
                }
                :root {
                    --tblr-font-sans-serif: 'LocalFont', Arial, sans-serif;
                }
            </style>
        {{else}}
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family={{font}}&display=fallback">
        <style>
            :root {
                --tblr-font-sans-serif: '{{font}}',
                Arial,
                sans-serif;
            }
        </style>
        {{/if}}
    {{/if}}

    <script src="{{static_path 'sqlpage.js'}}" defer nonce="{{@csp_nonce}}"></script>
    {{#each (to_array javascript)}}
        {{#if this}}
            <script src="{{this}}" defer nonce="{{@../csp_nonce}}"></script>
        {{/if}}
    {{/each}}
    {{#each (to_array javascript_module)}}
        {{#if this}}
            <script src="{{this}}" type="module" defer nonce="{{@../csp_nonce}}"></script>
        {{/if}}
    {{/each}}

    <meta name="viewport" content="width=device-width, initial-scale=1" />
    {{#if title}}
        <meta property="og:title" content="{{title}}" />
    {{/if}}
    {{#if description}}
        <meta name="description" content="{{description}}" />
        <meta property="og:description" content="{{description}}" />
    {{/if}}
    {{#if preview_image}}
        <meta property="og:image" content="{{preview_image}}" />
        <meta name="twitter:image" content="{{preview_image}}" />
    {{/if}}

    {{#if norobot}}
        <meta name="robots" content="noindex,nofollow">
    {{/if}}

    {{#if refresh}}
        <meta http-equiv="refresh" content="{{refresh}}">
    {{/if}}
    {{#if rss}}
        <link rel="alternate" type="application/rss+xml" title="{{title}}" href="{{rss}}">
    {{/if}}
    <meta name="generator" content="SQLPage v{{buildinfo 'CARGO_PKG_VERSION'}}" />
    {{#if social_image}}
        <meta property="og:image" content="{{social_image}}" />
    {{/if}}
</head>

{{!-- Partial for menu_items to not duplicate logic --}}
{{#*inline "menu-items"}}
    <ul class="navbar-nav {{#if sidebar}}pt-lg-3{{else}}ms-auto{{/if}}">
        {{~#each (to_array menu_item)~}}
            {{~#if (or (eq (typeof this) 'object') (and (eq (typeof this) 'string') (starts_with this '{')))}}
                {{~#with (parse_json this)}}
                    {{#if (or (or this.title this.icon) this.image)}}
                        <li class="nav-item{{#if this.submenu}} dropdown{{/if}}{{#if this.active}} active{{/if}}">
                            <a class="nav-link {{#if this.active}}active {{/if}}{{#if this.submenu}}dropdown-toggle{{/if}}" href="{{#if this.link}}{{this.link}}{{else}}#{{/if}}"
                                {{~#if this.submenu}}
                                    data-bs-toggle="dropdown"
                                    data-bs-auto-close="outside"
                                {{/if~}}
                                {{#if this.target}}target="{{this.target}}"{{/if}}
                                {{#if this.submenu}}role="button"{{/if}}
                            >
                                {{~#if this.image~}}
                                    <span {{~#if this.title}} class="me-1"{{/if}}>
                                        {{~#if (eq this.size 'sm')}}
                                            <img width=16 height=16 src="{{this.image}}">
                                        {{~else~}}
                                            <img width=24 height=24 src="{{this.image}}">
                                        {{~/if~}}
                                    </span>
                                {{~/if~}}
                                {{#if this.icon}}
                                    {{#if this.title}}<span class="me-1">{{/if}}
                                        {{~icon_img this.icon~}}
                                    {{#if this.title}}</span>{{/if}}
                                {{/if}}
                                {{~this.title~}}
                            </a>
                            {{~#if this.submenu~}}
                                <div class="dropdown-menu dropdown-menu-end" data-bs-popper="static">
                                    {{~#each this.submenu~}}
                                        {{#if (or (or this.title this.icon) this.image)}}
                                            <a class="dropdown-item{{#if this.active}} active{{/if}}" href="{{this.link}}" {{#if this.target}}target="{{this.target}}"{{/if}}>
                                                {{~#if this.image~}}
                                                    <span {{~#if this.title}} class="me-1"{{/if}}>
                                                        {{~#if (eq ../this.size 'sm')}}
                                                            <img width=16 height=16 src="{{this.image}}">
                                                        {{~else~}}
                                                            <img width=24 height=24 src="{{this.image}}">
                                                        {{~/if~}}
                                                    </span>
                                                {{~/if~}}
                                                {{#if this.icon}}
                                                    {{#if this.title}}<span class="me-1">{{/if}}
                                                        {{~icon_img this.icon~}}
                                                    {{#if this.title}}</span>{{/if}}
                                                {{/if}}
                                                {{~this.title~}}
                                            </a>
                                        {{~/if~}}
                                    {{~/each~}}
                                </div>
                            {{/if}}
                        </li>
                    {{/if}}
                {{/with}}
            {{~else}}
                {{~#if (gt (len this) 0)~}}
                    <li class="nav-item">
                        <a class="nav-link text-capitalize" href="{{this}}.sql">{{this}}</a>
                    </li>
                {{~/if~}}
            {{~/if~}}
        {{~/each}}
    </ul>
    {{#if search_target}}
        <form class="d-flex" role="search" action="{{search_target}}">
            <input class="form-control me-2" type="search" placeholder="{{default search_placeholder 'Search'}}" aria-label="{{default search_placeholder 'Search'}}" name="search" value="{{search_value}}">
            <button class="btn btn-outline-success" type="submit">{{default search_button 'Search'}}</button>
        </form>
    {{/if}}
{{/inline}}

<body class="layout-{{#if sidebar}}fluid{{else}}{{default layout 'boxed'}}{{/if}}" {{#if theme}}data-bs-theme="{{theme}}" {{/if}}>
    <div class="page">
        {{#if (any title navbar_title icon image menu_item search_target)}}
        <header id="sqlpage_header">
        {{#if sidebar}}
        <aside class="navbar navbar-vertical navbar-expand-lg" {{#if sidebar_theme}}data-bs-theme="{{sidebar_theme}}" {{/if}}>
            <div class="container-fluid">
                <button class="navbar-toggler collapsed" type="button" data-bs-target="#sidebar-menu" aria-controls="sidebar-menu" data-bs-toggle="collapse" aria-expanded="false" aria-label="{{default navbar_toggle_label 'Toggle navigation'}}">
                    <span class="navbar-toggler-icon"></span>
                </button>
                <a class="navbar-brand d-inline ps-2 text-truncate" href="{{#if link}}{{link}}{{else}}/{{/if}}">
                    {{#if image}}
                        <img src="{{image}}" alt="{{#unless (default navbar_title title)}}{{default title 'Home'}}{{/unless}}" height="32" class="navbar-brand-image">
                    {{/if}}
                    {{#if icon}}
                        {{~icon_img icon~}}
                    {{/if}}
                    <span class="pe-2 pe-lg-0 align-middle">{{default navbar_title title}}</span>
                </a>
                <div class="navbar-collapse collapse" id="sidebar-menu">
                    {{> menu-items menu_item=menu_item}}
                </div>
            </div>
        </aside>
        {{else}}
        <nav class="navbar navbar-expand-md navbar-light{{#if fixed_top_menu}} fixed-top{{/if}}">
            <div class="container-fluid gap-2 justify-content-start" style="min-width:0">
                <a class="navbar-brand" href="{{#if link}}{{link}}{{else}}/{{/if}}">
                    {{#if image}}
                        <img src="{{image}}" alt="{{title}}" width="32" height="32" class="navbar-brand-image">
                    {{/if}}
                    {{#if icon}}
                        {{~icon_img icon~}}
                    {{/if}}
                </a>
                <span class="mb-0 fs-2 text-truncate flex-grow-1" style="flex-basis:0">
                    <a class="text-decoration-none text-body" href="{{#if link}}{{link}}{{else}}/{{/if}}">{{default navbar_title title}}</a>
                </span>
                {{#if (or menu_item search_target)}}
                <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbar-menu" aria-controls="navbar-menu" aria-expanded="false" aria-label="{{default navbar_toggle_label 'Toggle navigation'}}">
                    <span class="navbar-toggler-icon"></span>
                </button>
                <div class="collapse navbar-collapse flex-grow-0" id="navbar-menu">
                    {{> menu-items menu_item=menu_item}}
                </div>
                {{/if}}
            </div>
        </nav>
        </header>
    {{/if}}
{{/if}}
        <div class="page-wrapper">
            <main class="page-body container-xl flex-grow-1 px-md-5 px-sm-3 {{#if fixed_top_menu}}mt-5{{#unless (eq layout 'boxed')}} pt-5{{/unless}}{{else}} mt-3{{/if}}" id="sqlpage_main_wrapper">
                {{~{body}~}}
            </main>

            {{#unless (eq footer '')}}
                <footer class="w-100 text-center fs-6 my-2 text-secondary" id="sqlpage_footer">
                    {{#if footer}}
                        {{{markdown footer}}}
                    {{else}}
                        <!-- You can change this footer using the 'footer' parameter of the 'shell' component -->
                        Built with <a class="text-reset" href="https://sql-page.com"
                            title="SQLPage v{{buildinfo 'CARGO_PKG_VERSION'}}">SQLPage</a>
                    {{/if}}
                </footer>
            {{/unless}}
        </div>
    </div>
</body>
</html>
$template$),
('status_bar', $template$<style nonce="{{@csp_nonce}}">
    /* Tabler's boxed page normally contains fixed elements. Let the bar use the viewport. */
    :is(.layout-boxed, html[data-bs-layout="boxed"] body) > .page:has(.status-bar.fixed-bottom) {
        contain: none;

        /* Keep the boxed menu anchored to the page. */
        > #sqlpage_header > .fixed-top {
            position: absolute;
        }
    }
    .status-bar > * + :last-child {
        margin-inline-start: auto;
    }
    .status-bar > a:focus-visible {
        outline-offset: -2px;
    }
</style>
<div role="status" aria-label="{{default label 'Status bar'}}"
    {{#if id}}id="{{id}}"{{/if}}
    class="status-bar d-flex divide-x overflow-x-auto bg-surface fs-5 {{#if (default fixed true)}}fixed-bottom border-top{{else}}my-2 border rounded{{/if}} {{class}}">
    {{#each each_row}}
        {{#if link}}<a href="{{link}}"{{else}}<span{{/if}}
            class="d-flex flex-shrink-0 align-items-center gap-1 text-nowrap px-3 py-1 {{#if color}}text-{{color}}{{/if}} {{class}}"
            {{#if tooltip}}data-bs-toggle="tooltip" title="{{tooltip}}"{{/if}}>
            {{#if icon}}<span aria-hidden="true">{{~icon_img icon 16~}}</span>{{/if}}
            {{#if title includeZero=true}}{{title}}{{else}}<span class="visually-hidden">{{tooltip}}</span>{{/if}}
        {{#if link}}</a>{{else}}</span>{{/if}}
    {{/each}}
</div>
$template$),
('steps', $template${{#if id}}<a id="{{id}}" />{{/if}} 
{{#if title}}
    <h2 class="mt-3 mb-0">{{title}}</h2>
{{/if}}
{{#if description}}
    <p>{{description}}</p>
{{/if}}
<div class="steps {{#if color}}steps-{{color}}{{/if}} {{#if counter}}steps-counter{{/if}} my-2">
    {{#each each_row}}
        {{#if link}}
            <a href="{{link}}"
        {{else}}
        <span
        {{/if}}
            class="step-item px-1 {{#if active}}active{{/if}}"
        {{#if description}}data-bs-toggle="tooltip" title="{{description}}"{{/if}}
    >
        {{#if icon}}
            {{~icon_img icon~}}
        {{/if}}
        {{title}}
        {{#if link}}</a>{{else}}</span>{{/if}}
    {{/each}}
</div>
$template$),
('tab', $template$<ul class="nav nav-bordered mb-3 {{#if center}}justify-content-evenly{{/if}} {{class}}" {{#if id}}id="{{id}}"{{/if}}>
    {{~#each each_row~}}
    <li class="nav-item {{class}}" {{#if id}}id="{{id}}"{{/if}}>
        <a 
            class="nav-link {{#if active~}}
                active
            {{~/if}} {{#if color~}}
                text-{{color}}{{#if active}} border-{{color}}{{/if}}
            {{~/if}} {{#if center~}}
                mx-auto
            {{~/if}}"

            href="{{#if link}}
                {{~link~}}
            {{~else~}}
                ?tab={{title}}{{#if id}}#{{id}}{{/if}}
            {{~/if}}"

            {{#if description~}}
                title="{{description}}"
            {{~/if}}
            >
            {{~#if icon~}}
            <span class="me-1">
                {{~icon_img icon 20~}}
            </span>
            {{~/if}}
            {{~title~}}
        </a>
    </li>
    {{~/each~}}
</ul>
$template$),
('table', $template$<div class="card my-2 {{class}}" {{#if overflow}}style="width: fit-content;"{{/if}} {{#if id}}id="{{id}}"{{/if}}>
    {{#if title}}
        <div class="card-header">
            <h2 class="card-title">{{title}}</h2>
        </div>
    {{/if}}
    <div class="card-body p-0" data-pre-init="table">
        {{#if (or search initial_search_value)}}
        <div class="p-3">
            <input
                id="{{@component_index}}-search"
                type="search"
                class="form-control form-control-rounded fs-6 search"
                placeholder="{{default search_placeholder 'Search…'}}"
                value="{{initial_search_value}}"
                {{#if initial_search_value}}autocomplete="off"{{/if}}
            >
        </div>
        {{/if}}
        <div tabindex="0" class="table-responsive
            {{~#if freeze_columns}} table-freeze-columns text-nowrap {{/if~}}
            {{~#if freeze_headers}} table-freeze-headers text-nowrap {{/if~}}
            {{~#if freeze_footers}} table-freeze-footers text-nowrap {{/if~}}
        ">
            <table class="table
            {{~#if striped_rows}} table-striped {{/if~}}
            {{~#if striped_columns}} table-striped-columns {{/if~}}
            {{~#if hover}} table-hover {{/if~}}
            {{~#if border}} table-bordered {{/if~}}
            {{~#if small}} table-sm {{/if~}}
            "
            {{~#if number_format_locale}} data-number_format_locale="{{number_format_locale}}"{{/if~}}
            {{~#if number_format_digits}} data-number_format_digits="{{number_format_digits}}"{{/if~}}
            {{~#if currency}} data-currency="{{currency}}"{{/if~}}
            >
            {{#if description}}<caption class="text-center text-muted">{{description}}</caption>{{/if}}
                {{#each each_row}}
                    {{#if (eq @index 0)}}
                        {{! Since we are inside the first data row, render the header }}
                        <thead>
                        <tr>
                            {{#each this}}
                                {{#if (not (starts_with @key '_sqlpage_'))}}
                                <th class="
                                    _col_{{replace @key ' ' '_'~}}
                                    {{~#if (array_contains_case_insensitive ../../align_right @key)}} text-end {{/if~}}
                                    {{~#if (array_contains_case_insensitive ../../align_center @key)}} text-center {{/if~}}
                                "
                                    data-column_type="{{#if (array_contains_case_insensitive ../../embed @key)}}string{{else}}{{typeof this}}{{/if}}"
                                    {{~#if (array_contains_case_insensitive ../../raw_numbers @key)}} data-raw_number="1"{{/if~}}
                                    {{~#if (array_contains_case_insensitive ../../money @key)}} data-money="1"{{/if~}}
                                >
                                    {{~#if ../../sort~}}
                                        <button class="table-sort sort d-inline" data-sort="{{@key}}">{{@key}}</button>
                                    {{~else~}}
                                        {{~@key~}}
                                    {{~/if~}}
                                </th>
                                {{/if}}
                            {{/each}}
                            {{#if ../edit_url}}<th class="_col_edit text-center">Edit</th>{{/if}}
                            {{#if ../delete_url}}<th class="_col_delete text-center">Delete</th>{{/if}}
                            {{#each (to_array ../custom_actions)}}
                                <th class="_col_custom text-center">{{this.name}}</th>
                            {{/each}}

                            {{#each (to_array _sqlpage_actions)}}
                                <th class="_col_action text-center">{{this.name}}</th>
                            {{/each}}
                        </tr>
                        </thead>
                    <tbody class="table-tbody list">{{#delay}}</tbody>{{/delay}}
                    {{~/if~}}
                    {{!~ If this data row should go into the footer, close the <tbody>, open the <tfoot> ~}}
                    {{~#if _sqlpage_footer~}} </tbody><tfoot> {{/if~}}
                    <tr class="{{_sqlpage_css_class}} {{#if _sqlpage_color}}bg-{{_sqlpage_color}}-lt{{/if}}" {{#if _sqlpage_id}}id="{{_sqlpage_id}}"{{/if}}>
                        {{~#each this~}}
                            {{~#if (not (starts_with @key '_sqlpage_'))~}}
                            <td class="align-middle _col_{{replace @key ' ' '_'~}}
                                {{~#if (array_contains_case_insensitive ../../align_right @key)}} text-end {{/if~}}
                                {{~#if (array_contains_case_insensitive ../../align_center @key)}} text-center {{/if~}}
                                {{~#if (array_contains_case_insensitive ../../monospace @key)}} font-monospace {{/if~}}
                            "
                                {{~#if (and this (array_contains_case_insensitive ../../embed @key))}} data-pre-init="embed" data-embed="{{this}}"{{/if~}}
                            >
                                {{~#if (array_contains_case_insensitive ../../embed @key)~}}
                                    {{~#if this~}}
                                        <div class="spinner-border spinner-border-sm" role="status" data-embed-loading>
                                            <span class="visually-hidden">Loading...</span>
                                        </div>
                                    {{~/if~}}
                                {{~else if (array_contains_case_insensitive ../../markdown @key)~}}
                                    {{{markdown this}}}
                                {{~else if (array_contains_case_insensitive ../../icon @key)~}}
                                    {{~icon_img this~}}
                                {{~else~}}
                                    {{this}}
                                {{~/if~}}
                            </td>
                            {{/if~}}
                        {{~/each~}}
                            {{#if ../edit_url}}
                            <td class="align-middle _col_edit text-center">
                                <a href="{{replace ../edit_url '{id}' _sqlpage_id}}" class="align-middle link-secondary _col_edit" data-action="edit" title="Edit">
                                    {{~icon_img 'edit'~}}
                                </a>
                            </td>
                            {{/if}}
                            {{#if ../delete_url}}
                            <td class="align-middle _col_delete text-center">
                                <a href="{{replace ../delete_url '{id}' _sqlpage_id}}" class="align-middle link-secondary _col_delete" data-action="delete" title="Delete">
                                    {{~icon_img 'trash'~}}
                                </a>
                            </td>
                            {{/if}}
                            {{#each (to_array ../custom_actions)}}
                            <td class="align-middle _col_{{this.name}} text-center">
                                <a href="{{replace this.link '{id}' ../_sqlpage_id}}" class="align-middle link-secondary _col_{{this.name}}" data-action="{{this.name}}" title="{{default this.tooltip this.name}}">{{!Title property sets the tooltip text}}
                                    {{~icon_img this.icon~}}
                                </a>
                            </td>
                            {{/each}}

                            {{#each (to_array _sqlpage_actions)}}
                            <td class="align-middle _col_{{this.name}} text-center">
                                <a href="{{replace this.link '{id}' ../_sqlpage_id}}" class="align-middle link-secondary _col_{{this.name}}" data-action="{{this.name}}" title="{{default this.tooltip this.name}}">
                                    {{~icon_img this.icon~}}
                                </a>
                            </td>
                            {{/each}}
                    </tr>
                    {{!~ 
                        After this <tr> has been rendered, if this was a footer, we need to reopen a new <tbody> 
                        No need for another delayed closure since the previous one still applies
                    ~}}
                    {{~#if _sqlpage_footer}} </tfoot><tbody class="table-tbody list"> {{/if~}}
                {{/each}}
                {{flush_delayed}}

                {{! If not enough rows were rendered, we need to place a 'No data' cell. "Not enough rows" depends on the footer settings }}
                {{#if (not each_row)}}
                    <tbody class="table-tbody list">
                        <tr>
                            <td class="text-center">{{default empty_description 'No data'}}</td>
                        </tr>
                    </tbody>
                {{/if}}
            </table>
        </div>
    </div>
</div>
$template$),
('text', $template${{{~html~}}}
{{~#if title~}}
    <h1 id="{{id}}" class="mt-3 {{#if center}}text-center{{/if}}">{{title}}</h1>
{{~else~}}
    {{#if id}}
        <a id="{{id}}"></a>
    {{/if}}
{{~/if~}}
{{~#if contents_md~}}
    <div class="remove-bottom-margin {{#if center}}mx-auto{{/if}} {{#if article}}markdown article-text{{/if}}">
        {{{~markdown contents_md~}}}
    </div>
{{~/if~}}
{{~#if unsafe_contents_md~}}
    <div class="remove-bottom-margin {{#if center}}mx-auto{{/if}} {{#if article}}markdown article-text{{/if}}">
        {{{~markdown unsafe_contents_md 'allow_unsafe'~}}}
    </div>
{{~/if~}}
<p class="{{#if center}}mx-auto{{/if}} {{#if article}}markdown article-text{{/if}}">
    {{contents}}
    {{~#each each_row~}}
        {{~#if break~}}</p><p>{{~/if~}}
        {{~#if link~}}
        <a href="{{link}}">{{#delay}}</a>{{/delay}}
        {{~/if~}}
        {{~#if code~}}
        <code>{{#delay}}</code>{{/delay}}
        {{~/if~}}
        <span class="
            {{~#if color}}text-{{color}} {{/if~}}
            {{~#if bold}}fw-bold {{/if~}}
            {{~#if italics}}fst-italic {{/if~}}
            {{~#if underline}}text-decoration-underline {{/if~}}
            {{~#if size}}fs-{{minus 7 size}} {{/if~}}
        ">{{contents}}</span>
        {{~flush_delayed~}}
        {{~#if contents_md~}}
            {{{markdown contents_md}}}
        {{~/if~}}
        {{~#if unsafe_contents_md~}}
            {{{markdown unsafe_contents_md 'allow_unsafe'}}}
        {{~/if~}}
    {{~/each~}}
</p>
$template$),
('timeline', $template$<ul class="timeline {{#if simple}}timeline-simple{{/if}} {{class}}" {{#if id}}id="{{id}}"{{/if}}>
  {{#each each_row}}
  <li class="timeline-event {{class}}" {{#if id}}id="{{id}}"{{/if}}>
    <div class="timeline-event-icon {{#if color}}bg-{{color}}-lt{{/if}}">
        {{~icon_img (default icon 'git-commit')~}}
    </div>
    {{~#if link~}}
    <a class="card timeline-event-card" href="{{link}}">
    {{~else~}}
    <div class="card timeline-event-card">
    {{~/if~}}
      <div class="card-body">
        <div class="text-secondary float-end">{{date}}</div>
        {{~#if title}}<h4>{{title}}</h4>{{~/if~}}
        {{~#if (or description description_md)~}}
            <p class="text-secondary">
                {{~description~}}
                {{~#if description_md~}}
                    {{{markdown description_md}}}
                {{~/if~}}
            </p>
        {{~/if~}}
      </div>
    {{~#if link~}}
    </a>
    {{~else~}}
    </div>
    {{~/if~}}
  </li>
  {{/each}}
</ul>
$template$),
('title', $template$<h{{default level 1}} class="mt-2 mb-1 {{#if center}}text-center{{/if}} {{class}}" {{#if id}}id="{{id}}"{{/if}}>{{contents}}</h{{default level 1}}>
$template$),
('toast', $template$<div data-pre-init="toast-container" class="toast-container position-fixed p-3 mh-100 overflow-auto
  {{~#if (eq position 'top-start')}} top-0 start-0" data-sqlpage-toast-position="top-start"
  {{~else if (eq position 'top-center')}} top-0 start-50 translate-middle-x" data-sqlpage-toast-position="top-center"
  {{~else if (eq position 'bottom-start')}} bottom-0 start-0" data-sqlpage-toast-position="bottom-start"
  {{~else if (eq position 'bottom-center')}} bottom-0 start-50 translate-middle-x" data-sqlpage-toast-position="bottom-center"
  {{~else if (eq position 'bottom-end')}} bottom-0 end-0" data-sqlpage-toast-position="bottom-end"
  {{~else}} top-0 end-0" data-sqlpage-toast-position="top-end"{{/if}}>
<div
  {{~#if id}} id="{{id}}"{{/if}}
  {{~#if trigger}} data-toast-trigger="{{trigger}}"{{/if}} class="toast
    {{~#if color}} toast-colored bg-{{color}} text-{{#if (eq color 'white')}}light{{else}}{{color}}{{/if}}-fg{{/if}}
    {{~#if class}} {{class}}{{/if~}}
  " role="status" aria-live="polite" aria-atomic="true" data-pre-init="toast" data-bs-delay="{{default duration 5000}}" data-bs-autohide="{{#if (eq duration 0)}}false{{else}}true{{/if}}">
  <div class="toast-body d-flex align-items-start gap-2">
    {{~#if icon~}}
    <span class="flex-shrink-0" aria-hidden="true">{{~icon_img icon~}}</span>
    {{~/if~}}
    <div class="flex-fill overflow-auto">
      {{~#if title~}}<div class="fw-bold mb-1">{{title}}</div>{{~/if~}}
      {{~#if description_md~}}
      <div class="toast-description toast-description-markdown">{{{markdown description_md}}}</div>
      {{~else~}}
      {{~#if description~}}<div class="toast-description">{{description}}</div>{{~/if~}}
      {{~/if~}}
    </div>
    {{~#if (default dismissible true)~}}
    <button type="button" class="btn-close flex-shrink-0" data-bs-dismiss="toast" aria-label="Close notification"></button>
    {{~/if~}}
  </div>
</div>
</div>
$template$),
('tracking', $template$<div class="card my-2 col-md-{{default width 12}}{{#if center}} mx-auto{{/if}} {{class}}" {{#if id}}id="{{id}}"{{/if}}>
	<div class="card-body">
		<div class="d-flex align-items-center">
			<div class="subheader">{{title}}</div>
		</div>
		<div class="d-flex align-items-baseline remove-bottom-margin">
			<div class="h1 mb-3 me-2">{{#if information}}{{information}}{{/if}}</div>
		</div>
		<div class="d-flex align-items-baseline">
			<div class="mb-2 me-2 remove-bottom-margin">
				{{#if description_md}}
					{{{markdown description_md}}}
				{{else}}
					{{#if description}}{{description}}{{/if}}
				{{/if}}
			</div>
		</div>
		<div class="mt-2">
			<div class="tracking">
				{{#each each_row}}
					{{#if link}}
						<a href="{{link}}" class="tracking-block{{#if color}} bg-{{color}}{{/if}}" data-bs-toggle="tooltip" data-bs-placement="{{default ../placement "top"}}" title="{{title}}"></a>
					{{else}}
						<div role="img" aria-label="{{title}}" class="tracking-block{{#if color}} bg-{{color}}{{/if}}" data-bs-toggle="tooltip" data-bs-placement="{{default ../placement "top"}}" title="{{title}}"></div>
					{{/if}}
				{{/each}}
			</div>
		</div>
	</div>
</div>
$template$);
