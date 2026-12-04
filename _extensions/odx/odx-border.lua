-- The optional pink image border, for the PDF (odx.scss draws it in the HTML). It goes around an image with
-- {.odx-border}, or the images in a chunk with `#| classes: odx-border`. It runs after Quarto has built its figures (see
-- _extension.yml), so it doesn't get in the way of figure numbering.
if not quarto.format.isTypstOutput() then return {} end

-- A Typst box with a pink border (brand-color is the brand's palette, which Quarto defines in the PDF). The image keeps
-- its own size (e.g. width=75%)
local function bordered(image)
  return {
    pandoc.RawInline("typst", "#box(stroke: 1.5pt + brand-color.pink)["),
    image,
    pandoc.RawInline("typst", "]"),
  }
end

-- Quarto can move an image's classes to the figure or chunk around it, so check those too. (`false` stops the walk
-- going into what's already bordered)
local function border_inside(el)
  if el.classes:includes("odx-border") then
    return el:walk({ Image = bordered }), false
  end
end

return {
  {
    traverse = "topdown",
    Div = border_inside,
    Figure = border_inside,
    Image = function(image)
      if image.classes:includes("odx-border") then return bordered(image) end
    end,
  },
}
