# odx-quarto-template

![The example report, rendered to HTML](.github/screenshot.png)

This is a branded Quarto template for Oklahoma Data Exchange reports. One `.qmd` renders to both:

- **PDF** (via Typst): probably the preferred deliverable for most clients.
- **HTML**: one self-contained `.html` file (~2 MB). Could be really useful for interactive visuals, etc.

The colors, fonts and logo follow ODX's Visual Identity Guidelines.

## Start a new report

You need Quarto 1.8+ (`brew install --cask quarto`, or you can use the one bundled with Positron if you're using that). In an empty folder:

```bash
quarto use template OK-Data-Exchange/odx-quarto-template
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt   # If you're using Python. You can also just add these packages to your analysis project's environment
```

That gives you `_quarto.yml`, `_extensions/OK-Data-Exchange/odx/`, the example report (named after the folder), `odx_style.py`,
`images/` and `requirements.txt`. 

* Make sure you keep the report's `.qmd` in the same folder as `_quarto.yml` and `_extensions/`, because `_quarto.yml` is
what applies the brand styling. 
  * Also, don't start its file name with `_` (Quarto leaves those files out of the project).
  * Also be sure you type `OK-Data-Exchange` exactly as shown, because Quarto names the `_extensions/OK-Data-Exchange/` folder after it.

To update the template (i.e. if this repo gets updated), run `quarto update extension OK-Data-Exchange/odx-quarto-template` in the
report's folder. That updates everything in `_extensions/`. `odx_style.py` won't get updated by this though, so you'll have to replace that by hand if it changes.

## Set up the front matter

```yaml
title: "Program Outcomes Report"      # Change this to the title of your report
subtitle: "Optional"                  # Add an optional subtitle
prepared-for: "Partner Organization"  # Who is the report for? Gets added to the top right of the title block
confidential: "Confidential"          # This text gets added to the header. You can delete the line to hide it if it's not needed
author:
  - name: Your Name                   # You can also add multiple authors by adding more lines below this
date: last-modified
date-format: "MMMM D, YYYY"
format:
  odx-typst: default
  odx-html: default
```

**The summary box** goes at the top of the report body (right after your setup chunk) as a div, so it can use code-generated values and tables, like:

```markdown
::: {.odx-summary title="Executive Summary"}
ODX analyzed records for `{python} n_clients` clients...
:::
```

The `title` here is optional (it defaults to "Summary"). **The front matter's `abstract:` isn't shown, so use this instead.**

### Optional stuff:

- Set `odx-logo: <name>` to pick a different bundled logo (names below), `odx-logo: path/to/other-logo.png` to use your own, or `odx-logo: false` to hide it.
- `toc: true` adds a table of contents to the PDF. The HTML has one on by default.
- `section-numbering: "1.1"` numbers the headings.

Available logos (all in `_extensions/OK-Data-Exchange/odx/logos/`, listed in `_brand.yml`):

| Name | What it is |
|---|---|
| `horizontal-color` | Tree, "ODX" and the full name side by side. **The default** |
| `vertical-color` | Same, stacked |
| `horizontal-compact-color`, `vertical-compact-color` | Tree and "OK DATA EXCHANGE" (vector) |
| `horizontal-acronym-color`, `vertical-acronym-color` | Tree and "ODX" only |
| `mark-pink` | Just the tree (vector) |

Most come in `-black`, `-white` and `-pink-white` too (the white ones are for dark backgrounds so they probably won't look good here, I'm mostly just keeping them in here in case we ever decide to make a dark mode version of this). The non-compact PNGs are only 301px wide also, so they look a bit soft when zoomed. Ideally we'll get `.SVG` versions of those soon.

Code is hidden by default (`echo: false`). Use `#` for the report's sections.

You can add a thin pink border around any images via the `.odx-border` class (e.g. `![Caption](images/x.png){#fig-x .odx-border}`), or
`#| classes: odx-border` for a code generated chart.

## If you're using Python:

The layout, fonts and plain-table styling work in any language (Python, R, plain markdown). These helpers make
`great_tables` tables and `matplotlib` charts match the brand too. They're in `odx_style.py`, which needs to be in the same folder as the report:

```python
from odx_style import COLORS, PALETTE, odx_table, use_odx_matplotlib

use_odx_matplotlib()                    # brand colors + Inter for every matplotlib chart after this
odx_table(GT(df).tab_header("Title"))   # great_tables in the brand, set up to look identical in PDF and HTML formats
odx_table(GT(df), width=0.8)            # optional: tables fit their content by default; this makes one 80% of the page wide
COLORS["plum"]                          # get any brand color by name
```

## Rendering the report

```bash
quarto render report.qmd                 # render both PDF and HTML versions
quarto render report.qmd --to odx-typst  # render the PDF only
quarto preview report.qmd                # get a live preview while writing
```

Use the Python environment that has the packages above, either activated or via `QUARTO_PYTHON=.venv/bin/python`.

## Note on colors and fonts

| Name | Hex | Use for |
|---|---|---|
| pink | `#ed4593` | Accents, the one series a chart is about, rules. **Not great for text**, since it has low contrast on white backgrounds. |
| plum ("Dark Plum") | `#52323e` | Headings, links, table headers, other chart series |
| pinkgray | `#e4dee0` | Stripes, backgrounds |
| black | `#000000` | Body text |
| white | `#ffffff` | Backgrounds |
| blue, green, yellow (support) | `#50c6e5`, `#9dcb45`, `#eaca45` | For charts, mostly. |

Fonts: uses **Inter** for headings and body text, and **JetBrains Mono** (a free stand-in for the guidelines' Code Saver,
which we can't redistribute because of Adobe) for code and the small labels around the page.

## Known issues

- **There's one warning that pops up during rendering that you can just ignore:** great_tables tables print `(W) invalid font weight initial` when rendering the PDF. 
It comes from Quarto translating great_tables' CSS, but the output is fine so don't worry about it.
