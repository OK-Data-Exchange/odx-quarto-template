-- Passes a logo to the HTML and Typst title blocks as `odx-logo`. The front matter's `odx-logo` can be the name of one
-- of the brand's logos (listed in _brand.yml, e.g. `odx-logo: vertical-color`), a path to your own file
-- (`odx-logo: path/to/logo.png`), or `false` to hide it. Leave it out for the default (_brand.yml's `medium` logo).
function Meta(meta)
  local given = meta["odx-logo"]
  if given == false then return end  -- hidden

  local path
  if given == nil or given == true then
    local logo = quarto.brand.get_logo("light", "medium")
    path = logo and logo.path
  else
    local value = pandoc.utils.stringify(given)
    local named = quarto.brand.get_logo("light", value)  -- nil unless it's one of the brand's logo names
    path = named and named.path or value
  end

  if path == nil then
    meta["odx-logo"] = nil
  elseif quarto.format.isTypstOutput() then
    -- raw, so Pandoc doesn't escape the path's underscores into Typst markup
    meta["odx-logo"] = pandoc.MetaInlines({ pandoc.RawInline("typst", path) })
  else
    meta["odx-logo"] = pandoc.MetaString(path)
  end
  return meta
end

-- The summary box: a div in the body, so it can use calculated values (the front matter's `abstract` can't, and isn't shown):
--   ::: {.odx-summary title="Executive Summary"}
--   Text with `{python} inline code`...
--   :::
-- The HTML styles the div directly (odx.scss). The PDF has no styles for divs, so it's turned into the same box here.
-- `title` is optional and defaults to "Summary".
function Div(el)
  if not el.classes:includes("odx-summary") then return end
  local title = el.attributes["title"] or "Summary"
  el.attributes["title"] = nil  -- otherwise it would show up as a hover tooltip

  if quarto.format.isTypstOutput() then
    local blocks = pandoc.List({
      pandoc.RawBlock("typst", "#block(width: 100%, fill: brand-color.pinkgray.lighten(55%), stroke: (left: 3pt + brand-color.pink), inset: (x: 12pt, y: 10pt), below: 1.6em)["),
      pandoc.RawBlock("typst", "#text(weight: \"semibold\", fill: brand-color.plum)["),
      pandoc.Plain({ pandoc.Str(title) }),  -- as content, so Pandoc escapes any special characters in it
      pandoc.RawBlock("typst", "]"),
      pandoc.RawBlock("typst", "#parbreak()"),
    })
    blocks:extend(el.content)
    blocks:insert(pandoc.RawBlock("typst", "]"))
    return blocks
  end

  el.content:insert(1, pandoc.Div({ pandoc.Plain({ pandoc.Str(title) }) }, pandoc.Attr("", { "odx-summary-title" })))
  return el
end
