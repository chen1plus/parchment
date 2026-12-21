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
// Kami colors; change any entry to retheme the document
#let palette = (
  paper: rgb("#f5f4ed"),   // parchment page
  ink: rgb("#141413"),     // near-black body text
  title: rgb("#141413"),
  heading: rgb("#1B365D"), // brand navy, level-1 headings
  subheading: rgb("#3d3d3a"),
  accent: rgb("#1B365D"),  // title rule and other accents
  link: rgb("#1B365D"),
  // ...ivory code and table surfaces, stone muted text, olive quotes, and tag-blue notes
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

`palette` is also exported from `lib.typ`, so document-level components such as callout boxes can reuse its colors:

```typst
#import "lib.typ": palette

#let note(body) = block(
  body,
  width: 100%,
  inset: (x: 12pt, y: 9pt),
  radius: 2pt,
  fill: palette.note-bg,
  stroke: (left: 3pt + palette.note-rule),
)
```
