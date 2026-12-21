#import "@preview/codly:2.0.0" as codly

// Kami palette, grouped into canvas, colors, and neutrals.
#let palette = (
  // Page backgrounds and surfaces
  canvas: (
    pages: rgb("#f5f4ed"), // parchment
    surfaces: rgb("#faf9f5"), // ivory
    inline: rgb("#f0eee6"), // inline-code-bg
  ),
  // Brand accent, its tints, and the warm warning accent
  colors: (
    ink: rgb("#1B365D"), // brand: headings, links, accents
    tag: rgb("#e4ecf5"), // tag-bg
  ),
  // Warm grays, borders, and hairlines
  neutrals: (
    black: rgb("#141413"), // near-black: body text and titles
    dark: rgb("#3d3d3a"), // dark-warm: subheadings, inline code
    olive: rgb("#504e49"), // quotes
    stone: rgb("#6b6a64"), // muted text, captions, footers
    border: rgb("#e8e6dc"), // primary rules and borders
    line: rgb("#d8d5c8"), // strongest hairline
  ),
)

// Colors for code blocks: surfaces and ink come from the palette above,
// while the syntax hues stay here. All syntax colors keep at least 4.5:1
// contrast against `code-palette.background`.
#let code-palette = (
  background: palette.canvas.surfaces,
  border: palette.neutrals.border,
  ink: palette.neutrals.black,
  muted: palette.neutrals.stone, // comments
  keyword: palette.colors.ink, // brand navy
  string: rgb("#8b4513"), // warm brown
  constant: rgb("#7a5a00"), // muted ochre
  function: rgb("#2d5a8a"), // brand-light
  type: rgb("#2f5d44"), // pine green
)

#let fonts = (
  body: (
    "Libertinus Serif",
    "Songti TC",
    "Noto Serif TC",
    "Noto Serif CJK TC",
  ),
  head: (
    "SF Pro Text",
    "PingFang TC",
    "Noto Sans TC",
    "Noto Sans CJK TC",
  ),
  title: ("SF Pro Display",),
)

#let fsize = (
  title: 20pt,
  h1: 15pt,
  h2: 13pt,
  body: 12pt,
  footer: 9pt,
)

// TextMate theme (plist) for codly syntax highlighting. Beyond the basic
// token types, these rules cover markup tags/attributes, decorators,
// language variables, markup, and support classes/constants. Plain
// identifiers keep the foreground color.
#let kami-syntax(foreground, comment, keyword, string-color, constant, function-color, type-color) = {
  let rule(scope, color) = (
    "<dict><key>scope</key><string>"
      + scope
      + "</string><key>settings</key><dict><key>foreground</key><string>"
      + color.to-hex()
      + "</string></dict></dict>"
  )
  bytes(
    "<?xml version=\"1.0\"?><plist version=\"1.0\"><dict><key>settings</key><array>"
      + "<dict><key>settings</key><dict><key>foreground</key><string>"
      + foreground.to-hex()
      + "</string></dict></dict>"
      + rule("comment, markup.quote", comment)
      + rule(
        "keyword, storage, variable.language, meta.preprocessor, entity.name.tag, "
          + "punctuation.definition.tag, markup.heading, markup.list",
        keyword,
      )
      + rule(
        "string, markup.raw, markup.link.url, markup.underline.link, invalid",
        string-color,
      )
      + rule(
        "constant, support.constant, variable.other.constant, variable.constant, " + "entity.other.attribute-name",
        constant,
      )
      + rule(
        "entity.name.function, support.function, meta.function.decorator, "
          + "meta.decorator, meta.annotation, variable.function, markup.link",
        function-color,
      )
      + rule(
        "entity.name.type, entity.name.class, support.type, support.class, "
          + "entity.name.section, entity.name.namespace",
        type-color,
      )
      + "</array></dict></plist>",
  )
}

// TextMate theme built from code-palette for codly syntax highlighting.
#let code-theme = kami-syntax(
  code-palette.ink,
  code-palette.muted,
  code-palette.keyword,
  code-palette.string,
  code-palette.constant,
  code-palette.function,
  code-palette.type,
)

#let jotting(
  title: [Title],
  author: [Name],
  date: [Date],
  lang: "en",
  pg-num: false,
  body,
) = {
  set list(indent: .5em)
  set enum(indent: .5em)
  set heading(numbering: "1.1")

  let footer = if pg-num {
    set text(fill: palette.neutrals.stone, font: fonts.head, size: fsize.footer)
    context { align(center)[#counter(page).display()] }
  } else { none }

  set text(lang: lang, region: "tw", fill: palette.neutrals.black)
  set text(font: fonts.body, size: fsize.body)
  set text(bottom-edge: -.2em, top-edge: .8em)
  set page(footer: footer, paper: "a4", fill: palette.canvas.pages)

  let leading = if lang == "en" { .5 } else { .6 } * fsize.body
  set par(leading: leading, justify: true, spacing: 2.5 * leading)

  show heading: set text(font: fonts.head, weight: "bold", fill: palette.neutrals.dark)
  show heading.where(level: 1): it => block(
    above: 1.5 * fsize.h1,
    below: 1.1 * leading,
    sticky: true,
    text(size: fsize.h1, fill: palette.colors.ink, it),
  )
  show heading.where(level: 2): it => block(
    above: 1.4 * fsize.h2,
    below: 1.1 * leading,
    sticky: true,
    text(size: fsize.h2, it),
  )

  show link: set text(fill: palette.colors.ink)

  show quote: it => block(
    width: 100%,
    above: 1.4em,
    below: 1.4em,
    inset: (left: 14pt, right: 4pt),
    stroke: (left: 2pt + palette.neutrals.line),
  )[
    #set text(fill: palette.neutrals.olive)
    #it.body
    #if it.attribution != none [
      #v(.4em)
      #text(size: .9em, fill: palette.neutrals.stone)[—#it.attribution]
    ]
  ]

  show figure: set text(size: .9em)
  show figure: set par(leading: .9 * leading, justify: false)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(fill: palette.neutrals.stone)
  show footnote: set text(fill: palette.neutrals.stone)
  set highlight(fill: palette.colors.tag)

  // Inline code: warm beige chip with sepia text (outset paints the chip
  // without adding to the line width or height)
  show raw.where(block: false): it => box(
    fill: palette.canvas.inline,
    outset: (x: 1.5pt, y: 1.5pt),
    radius: 1.5pt,
    text(fill: palette.neutrals.dark, it),
  )

  // Code blocks: ivory surface with muted Kami syntax colors
  set raw(theme: code-theme)
  show: codly.theme(
    "one-light",
    foreground: code-palette.ink,
    muted: code-palette.muted,
    fill: code-palette.background,
    accent: code-palette.keyword,
    stroke: 0.5pt + code-palette.border,
    radius: 2pt,
    syntax: code-theme,
  )
  show: codly.set_(lang-position: none, number-enabled: false)
  show: codly.set_(leading: .2em, padding: (bottom: .3em, top: .2em, x: .4em))
  show raw.where(block: true): codly.new

  // Default table look; documents can still override with table.hline etc.
  set table(inset: (x: 6pt, y: 4pt), stroke: 0.5pt + palette.neutrals.border)

  // The title block
  block(above: 0pt, below: 0pt, width: 100%)[#{
    set par(justify: false)

    block(above: 0pt, below: 0pt, width: 100%)[#{
      set text(
        font: fonts.title + fonts.head,
        size: fsize.title,
        weight: "bold",
        fill: palette.neutrals.black,
      )
      title
    }]

    block(above: 1.5 * leading, below: 0pt, rect(fill: palette.colors.ink, height: 1pt, width: 100%))
    block(above: 1.5 * leading, below: 0pt, width: 100%)[
      #set text(fill: palette.neutrals.stone)
      #author #text(fill: palette.colors.ink, weight: "bold")[·] #date
    ]
    v(leading)
  }]

  body
}
