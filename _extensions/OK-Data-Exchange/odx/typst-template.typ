// The ODX report layout for PDF (Typst). typst-show.typ calls this with the report's front matter and the brand's colors.

#let odx-report(
  title: none,
  subtitle: none,
  authors: none,
  date: none,
  abstract: none,
  abstract-title: none,
  prepared-for: none,
  confidential: none,
  logo: none,
  colors: (:),
  lang: "en",
  region: "US",
  font: none,
  fontsize: 10.5pt,
  heading-family: none,
  codefont: none,
  sectionnumbering: none,
  toc: false,
  toc_title: none,
  toc_depth: none,
  toc_indent: 1.5em,
  doc,
) = {
  let pink = colors.pink
  let plum = colors.plum
  let pinkgray = colors.pinkgray
  let black = colors.black
  let muted = black.lighten(45%)  // gray, for secondary text
  // The guidelines' "support" font (our stand-in for it), for the small labels around the page
  let support-font = if codefont != none { codefont } else { font }

  // Document metadata (for PDF accessibility)
  set document(title: title) if title != none
  set document(
    author: authors.map(author => content-to-string(author.name)).join(", ", last: " & "),
  ) if authors != none and authors != ()

  // Body text. (Quarto applies the rest of _brand.yml's typography itself: the text color, line height, and the headings'
  // and links' font, weight, color and underline)
  set text(lang: lang, region: region, size: fontsize)
  set text(font: font) if font != none
  set par(spacing: 1.2em)
  show raw: set text(font: codefont) if codefont != none
  // Inline code: black on a light gray background, like the HTML
  show raw.where(block: false): it => box(
    fill: rgb("#eef0f2"), inset: (x: 2.5pt), outset: (y: 2.5pt), radius: 2pt,
    text(fill: black, it),
  )
  set list(indent: 0.5em)
  set enum(indent: 0.5em)

  // Cross-references ("Table 1") are links in the HTML, so they look like links here too (Quarto styles only real links)
  show ref: it => underline(text(fill: plum, it))

  // Headings: a short pink bar under each top-level one
  set heading(numbering: sectionnumbering)
  show heading.where(level: 1): it => block(above: 2em, below: 1em, sticky: true)[
    #set text(size: 1.5em)
    #it
    #v(-0.1em)
    #box(width: 2.5em, height: 2.5pt, fill: pink)
  ]
  show heading.where(level: 2): set text(size: 1.2em)
  show heading.where(level: 2): set block(above: 1.6em, below: 0.8em)
  show heading.where(level: 3): set text(size: 1.05em)

  // Tables: a plum header row and light stripes on the 2nd, 4th, ... rows, like great_tables' (whose own cell colors
  // win)
  set table(
    inset: (x: 6pt, y: 5pt),
    stroke: (x, y) => if y > 0 { (bottom: 0.5pt + pinkgray) },
    fill: (x, y) => if y == 0 { plum } else if calc.even(y) { pinkgray.lighten(55%) },
  )
  show table.cell.where(y: 0): set text(fill: white, weight: "semibold")
  show table: set text(size: 0.9em)
  // Make sure tables are centered (only applies to tables narrower than the page, cells keep their own alignment)
  show table: it => align(center, it)

  // Captions
  show figure.caption: set text(size: 0.9em, fill: muted)

  // Running header (after page 1) and footer. `background: none` removes the brand logo Quarto puts on every page
  // (the title block shows it once instead)
  set page(
    background: none,
    header: context {
      if counter(page).get().first() > 1 {
        set text(size: 0.75em, fill: muted, font: support-font)
        grid(
          columns: (1fr, auto),
          align: (left + bottom, right + bottom),
          [#title],
          [#if confidential != none { text(fill: plum, weight: "semibold", upper(confidential)) }],
        )
        v(-0.4em)
        line(length: 100%, stroke: 0.5pt + pinkgray)
      }
    },
    footer: context {
      set text(size: 0.75em, fill: muted, font: support-font)
      line(length: 100%, stroke: 0.5pt + pinkgray)
      v(-0.4em)
      grid(
        columns: (1fr, auto),
        align: (left, right),
        [Oklahoma Data Exchange #h(0.4em) · #h(0.4em) #link("https://www.okdataexchange.org/")[okdataexchange.org]],
        [Page #counter(page).display() of #counter(page).final().first()],
      )
    },
  )

  // Title block
  block(width: 100%, below: 1.6em)[
    #grid(
      columns: (1fr, auto),
      align: (left + horizon, right + horizon),
      [#if logo != none { image(logo, height: 0.7in) }],
      [
        #set text(size: 0.9em, fill: muted)
        #if confidential != none {
          box(stroke: 0.75pt + pink, radius: 2pt, inset: (x: 5pt, y: 3pt))[
            #text(size: 0.8em, fill: plum, weight: "semibold", tracking: 0.06em, font: support-font, upper(confidential))
          ]
          linebreak()
        }
        #if prepared-for != none [Prepared for #text(fill: plum, weight: "semibold")[#prepared-for]]
      ],
    )
    #v(0.5em)
    #line(length: 100%, stroke: 3.5pt + pink)
    #v(0.7em)
    #if title != none {
      // (its own block, so the gap below it is set here rather than scaled up from the title's large text)
      block(below: 1.2em, {
        set par(leading: 0.45em)
        text(size: 2.1em, weight: "bold", fill: plum, font: if heading-family != none { heading-family } else { font })[#title]
      })
    }
    #if subtitle != none {
      text(size: 1.25em, fill: muted)[#subtitle]
    }
    // Author(s) and date on one line: "Your Name · December 4, 2026" (the HTML does the same in odx.scss)
    #if (authors != none and authors != ()) or date != none {
      v(0.4em)
      set text(size: 0.95em, fill: muted)
      let parts = if authors != none and authors != () { authors.map(author => author.name) } else { () }
      if date != none { parts.push(date) }
      parts.join(h(0.5em) + [·] + h(0.5em))
    }
  ]

  // Summary box (the `abstract` in the front matter)
  if abstract != none {
    block(
      width: 100%,
      fill: pinkgray.lighten(55%),
      stroke: (left: 3pt + pink),
      inset: (x: 12pt, y: 10pt),
      below: 1.6em,
    )[
      #if abstract-title != none { text(weight: "semibold", fill: plum)[#abstract-title] }
      #parbreak()
      #abstract
    ]
  }

  if toc {
    show outline.entry.where(level: 1): set text(weight: "semibold", fill: plum)
    block(above: 0em, below: 2em)[
      #outline(title: if toc_title == none { auto } else { toc_title }, depth: toc_depth, indent: toc_indent)
    ]
  }

  doc
}
