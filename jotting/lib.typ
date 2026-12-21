#import "@preview/codly:2.0.0" as codly

// Kami palette: parchment paper, ivory surfaces, near-black ink, and a single
// navy brand accent, with warm olive and stone neutrals.
#let palette = (
  paper: rgb("#f5f4ed"),
  ink: rgb("#141413"),
  title: rgb("#141413"),
  heading: rgb("#1B365D"),
  subheading: rgb("#3d3d3a"),
  accent: rgb("#1B365D"),
  link: rgb("#1B365D"),
  muted: rgb("#6b6a64"),
  rule: rgb("#e8e6dc"),
  rule-strong: rgb("#d8d5c8"),
  quote: rgb("#504e49"),
  quote-rule: rgb("#d8d5c8"),
  code-bg: rgb("#faf9f5"),
  code-border: rgb("#e8e6dc"),
  code-ink: rgb("#141413"),
  code-muted: rgb("#6b6a64"),
  inline-bg: rgb("#f0eee6"),
  inline-ink: rgb("#3d3d3a"),
  table-head: rgb("#eef2f7"),
  table-zebra: rgb("#faf9f5"),
  mark: rgb("#e4ecf5"),
  note-bg: rgb("#faf9f5"),
  note-rule: rgb("#1B365D"),
  note-ink: rgb("#1B365D"),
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
        "constant, support.constant, variable.other.constant, variable.constant, "
          + "entity.other.attribute-name",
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

// Syntax colors for code blocks, built on Kami's palette: brand navy keywords,
// rust strings, muted ochre constants, brand-light functions, and pine green
// types. All token colors keep at least 4.5:1 contrast against `palette.code-bg`.
#let code-theme = kami-syntax(
  palette.code-ink,
  palette.code-muted,
  rgb("#1B365D"), // keyword
  rgb("#8b4513"), // string
  rgb("#7a5a00"), // constant
  rgb("#2d5a8a"), // function
  rgb("#2f5d44"), // type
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
    set text(fill: palette.muted, font: fonts.head, size: fsize.footer)
    context { align(center)[#counter(page).display()] }
  } else { none }

  set text(lang: lang, region: "tw", fill: palette.ink)
  set text(font: fonts.body, size: fsize.body)
  set text(bottom-edge: -.2em, top-edge: .8em)
  set page(footer: footer, paper: "a4", fill: palette.paper)

  let leading = if lang == "en" { .5 } else { .6 } * fsize.body
  set par(leading: leading, justify: true, spacing: 2.5 * leading)

  show heading: set text(font: fonts.head, weight: "bold", fill: palette.subheading)
  show heading.where(level: 1): it => block(
    above: 1.5 * fsize.h1,
    below: 1.1 * leading,
    sticky: true,
    text(size: fsize.h1, fill: palette.heading, it),
  )
  show heading.where(level: 2): it => block(
    above: 1.4 * fsize.h2,
    below: 1.1 * leading,
    sticky: true,
    text(size: fsize.h2, it),
  )

  show link: set text(fill: palette.link)

  show quote: it => block(
    width: 100%,
    above: 1.4em,
    below: 1.4em,
    inset: (left: 14pt, right: 4pt),
    stroke: (left: 2pt + palette.quote-rule),
  )[
    #set text(fill: palette.quote)
    #it.body
    #if it.attribution != none [
      #v(.4em)
      #text(size: .9em, fill: palette.muted)[—#it.attribution]
    ]
  ]

  show figure: set text(size: .9em)
  show figure: set par(leading: .9 * leading, justify: false)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(fill: palette.muted)
  show footnote: set text(fill: palette.muted)
  set highlight(fill: palette.mark)

  // Inline code: warm beige chip with sepia text (outset paints the chip
  // without adding to the line width or height)
  show raw.where(block: false): it => box(
    fill: palette.inline-bg,
    outset: (x: 1.5pt, y: 1.5pt),
    radius: 1.5pt,
    text(fill: palette.inline-ink, it),
  )

  // Code blocks: ivory surface with muted Kami syntax colors
  set raw(theme: code-theme)
  show: codly.theme(
    "one-light",
    foreground: palette.code-ink,
    muted: palette.code-muted,
    fill: palette.code-bg,
    accent: palette.accent,
    stroke: 0.5pt + palette.code-border,
    radius: 2pt,
    syntax: code-theme,
  )
  show: codly.set_(lang-position: none, number-enabled: false)
  show: codly.set_(leading: .2em, padding: (bottom: .3em, top: .2em, x: .4em))
  show raw.where(block: true): codly.new

  // Default table look; documents can still override with table.hline etc.
  set table(inset: (x: 6pt, y: 4pt), stroke: 0.5pt + palette.rule)

  // The title block
  block(above: 0pt, below: 0pt, width: 100%)[#{
    set par(justify: false)

    block(above: 0pt, below: 0pt, width: 100%)[#{
      set text(
        font: fonts.title + fonts.head,
        size: fsize.title,
        weight: "bold",
        fill: palette.title,
      )
      title
    }]

    block(above: 1.5 * leading, below: 0pt, rect(fill: palette.accent, height: 1pt, width: 100%))
    block(above: 1.5 * leading, below: 0pt, width: 100%)[
      #set text(fill: palette.muted)
      #author #text(fill: palette.accent, weight: "bold")[·] #date
    ]
    v(leading)
  }]

  body
}
