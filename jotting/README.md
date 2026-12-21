# Jotting

An A4 document template with no cover page, table of contents, or abstract; the document opens with a title, author, and date. It suits short reports and documents. Its colors follow Kami's palette: parchment paper, ivory surfaces, near-black ink, and a single navy brand accent for headings, rules, links, callouts, and tables, with warm olive and stone neutrals for quotes, captions, and code.

## Parameters

Here are the parameters:

| Parameter | Default   | Description                                 |
| --------- | --------- | ------------------------------------------- |
| `title`   | `[Title]` | The title                                   |
| `author`  | `[Name]`  | The author's name                           |
| `date`    | `[Date]`  | Displayed after `author` in the same line   |
| `lang`    | `"en"`    | Set to `"zh"` for Chinese                   |
| `pg-num`  | `false`   | When `true`, a centered page number appears |

Note that `lang` will adjust the leading and spacing.

## Usage

```typst
#import "lib.typ": jotting
#show: jotting.with(
  title: [This is an example],
  author: [Aaron Chen],
  date: [November 8, 2026],
)
```

## Customization

Fonts, font sizes, and colors are adjustable; edit these dictionaries at the top of `lib.typ`:

```typst
// Kami colors, grouped by role; change any entry to retheme the document
#let palette = (
  // Page backgrounds and surfaces
  canvas: (
    pages: rgb("#f5f4ed"),        // parchment
    surfaces: rgb("#faf9f5"),     // ivory: code blocks, table stripes, notes
    inline: rgb("#f0eee6"),       // inline-code-bg
  ),
  // Brand accent, its tints, and the warm warning accent
  colors: (
    ink: rgb("#1B365D"),          // brand: headings, links, accents
    light-ink: rgb("#2d5a8a"),    // brand-light
    tint: rgb("#eef2f7"),         // brand-tint: table header fill
    tag: rgb("#e4ecf5"),          // tag-bg: highlight
    warning: rgb("#8b4513"),      // breaking-fg
  ),
  // Warm grays, borders, and hairlines
  neutrals: (
    black: rgb("#141413"),        // near-black: body text and titles
    dark: rgb("#3d3d3a"),         // dark-warm: subheadings, inline code
    olive: rgb("#504e49"),        // quotes
    stone: rgb("#6b6a64"),        // muted text, captions, footers
    border: rgb("#e8e6dc"),       // primary rules and borders
    line: rgb("#d8d5c8"),         // strongest hairline
  ),
)

// Code block colors are kept separate; syntax hues are set here
#let code-palette = (
  background: palette.canvas.surfaces,
  border: palette.neutrals.border,
  ink: palette.neutrals.black,
  muted: palette.neutrals.stone,      // comments
  keyword: palette.colors.ink,
  string: palette.colors.warning,
  constant: rgb("#7a5a00"),
  function: palette.colors.light-ink,
  type: rgb("#2f5d44"),
)

// Fonts
#let fonts = (
  body: ("Libertinus Serif", "Songti TC", "Noto Serif TC"),
  head: ("SF Pro Text", "PingFang TC", "Noto Sans TC"),
  title: ("SF Pro Display",),  // prepended to head where used
)

// Font sizes for title, headings, body text, and footer
#let fsize = (title: 20pt, h1: 15pt, h2: 13pt, body: 12pt, footer: 9pt)
```

`palette` and `code-palette` are also exported from `lib.typ`, so document-level components such as callout boxes can reuse their colors:

```typst
#import "lib.typ": palette

#let note(body) = block(
  body,
  width: 100%,
  inset: (x: 12pt, y: 9pt),
  radius: 2pt,
  fill: palette.canvas.surfaces,
  stroke: (left: 3pt + palette.colors.ink),
)
```
