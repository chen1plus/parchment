# Jotting

An A4 document template with no cover page, table of contents, or abstract; the document opens with a title, author, and date. It suits short reports and documents. Its colors follow [Kami's palette](https://github.com/tw93/kami).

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

> [!NOTE]
> Customization is not recommended. The template is tuned as a whole, so changing one value may unbalance the rest.

To customize, edit these dictionaries at the top of `lib.typ`:

```typst
#let fonts = (...)
#let fsize = (...)
#let palette = (...)
```
