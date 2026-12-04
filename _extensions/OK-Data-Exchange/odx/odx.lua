-- Passes the brand's logo to the HTML and Typst title blocks as `odx-logo`. A report can use its own logo with
-- `odx-logo: path/to/logo.png` in the front matter, or hide it with `odx-logo: false`.
function Meta(meta)
  local given = meta["odx-logo"]
  if given == false then return end  -- hidden

  local path
  if given == nil or given == true then
    local logo = quarto.brand.get_logo("light", "medium")
    path = logo and logo.path
  else
    path = pandoc.utils.stringify(given)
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
