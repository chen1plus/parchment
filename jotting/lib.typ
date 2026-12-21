#import "@preview/codly:2.0.0" as codly

// Kami palette, grouped into canvas, colors, and neutrals.
#let palette = (
  // Page backgrounds and surfaces
  canvas: (
    pages: rgb("#f5f4ed"), // parchment
    surfaces: rgb("#faf9f5"), // ivory
    inline: rgb("#f0eee6"), // inline-code-bg
  ),
  // Brand accent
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
  ),
)

#let fsize = (title: 20pt, h1: 15pt, h2: 13pt, body: 12pt, footer: 9pt)
#let fonts = (
  body: ("Libertinus Serif", "Songti TC", "Noto Serif TC", "Noto Serif CJK TC"),
  head: ("SF Pro Text", "PingFang TC", "Noto Sans TC", "Noto Sans CJK TC"),
  title: ("SF Pro Display",),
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

  set text(bottom-edge: -.2em, top-edge: .8em)
  set text(lang: lang, region: "tw", size: fsize.body)
  set text(fill: palette.neutrals.black, font: fonts.body)
  set page(footer: footer, paper: "a4", fill: palette.canvas.pages)

  set highlight(fill: palette.colors.tag)
  show link: set text(fill: palette.colors.ink)
  let leading = if lang == "en" { .5 } else { .6 } * fsize.body
  set par(leading: leading, justify: true, spacing: 2.5 * leading)

  show heading: set text(fill: palette.neutrals.dark, font: fonts.head, weight: "bold")
  show heading.where(level: 1): it => block(above: 1.5 * fsize.h1, below: 1.1 * leading, sticky: true)[
    #text(fill: palette.colors.ink, size: fsize.h1, it)]
  show heading.where(level: 2): it => block(above: 1.4 * fsize.h2, below: 1.1 * leading, sticky: true)[
    #text(size: fsize.h2, it)]

  // -->
  show quote: it => block(
    width: 100%,
    above: 1.4em,
    below: 1.4em,
    inset: (left: 14pt, right: 4pt),
    stroke: (left: 2pt + palette.neutrals.border),
  )[
    #set text(fill: palette.neutrals.olive)
    #it.body
    #if it.attribution != none [
      #v(.4em)
      #text(size: .9em, fill: palette.neutrals.stone)[—#it.attribution]
    ]
  ]
  // <--

  show figure: set text(size: .9em)
  show figure: set par(leading: .9 * leading, justify: false)
  show figure.caption: set text(fill: palette.neutrals.olive)
  show figure.where(kind: table): set figure.caption(position: top)

  // -->
  // Default table look; documents can still override with table.hline etc.
  set table(inset: (x: 6pt, y: 4pt), stroke: 0.5pt + palette.neutrals.border)

  // Inline code: warm beige chip with sepia text (outset paints the chip
  // without adding to the line width or height)
  show raw.where(block: false): it => box(
    fill: palette.canvas.inline,
    outset: (x: 1.5pt, y: 1.5pt),
    radius: 1.5pt,
    text(fill: palette.neutrals.dark, it),
  )
  // <--

  // Code blocks
  show: codly.theme(
    "one-light",
    accent: palette.colors.ink,
    muted: palette.neutrals.stone,
    fill: palette.canvas.surfaces,
    foreground: palette.neutrals.black,
    stroke: .05em + palette.neutrals.border,
  )
  show: codly.set_(
    radius: .2em,
    leading: .2em,
    lang-position: none,
    number-enabled: false,
    padding: (bottom: .3em, top: .2em, x: .4em),
  )
  show raw.where(block: true): codly.new

  // The title block
  block(above: 0pt, below: 0pt, width: 100%)[#{
    set par(justify: false)

    block(above: 0pt, below: 0pt, width: 100%)[#{
      set text(
        fill: palette.neutrals.black,
        font: fonts.title + fonts.head,
        size: fsize.title,
        weight: "bold",
      )
      title
    }]

    block(above: 1.5 * leading, below: 0pt)[
      #rect(fill: palette.neutrals.dark, height: 1pt, width: 100%)
    ]

    block(above: 1.5 * leading, below: 0pt, width: 100%)[
      #set text(fill: palette.neutrals.dark)
      #author #text(weight: "bold")[·] #date
    ]

    v(leading)
  }]

  body
}
