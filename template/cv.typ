// template/cv.typ — page layout and building blocks for the CV.
// Look-alike of the LaTeX res.cls ("line" style) version in b-fg/CV.tex:
// US letter, 0.75in margins, New Computer Modern 10pt, bold flush-left
// section titles with an indented body, right-aligned dates, blue links,
// and a "Last updated" footer with the page number.

#import "bib.typ": load-bib, bib-list, bib-select, format-entry, rich, plain, mono

#let link-color = rgb("#0000ff")
#let body-indent = 12pt          // indentation of a section's body
#let date-width = 11%            // width of the right-aligned date column
#let section-skip = 1.6em        // vertical space before a section title

// Small round bullet, as the \sbullet of the LaTeX version.
#let bullet = text(size: 0.8em, sym.bullet)

// ---------------------------------------------------------------------------
// Document
// ---------------------------------------------------------------------------

#let cv(
  name: "",
  email: none,
  website: none,
  title: none,            // PDF metadata title (defaults to "CV <name>")
  author: none,           // PDF metadata author (defaults to name)
  date: datetime.today(), // "Last updated" date in the footer
  body,
) = {
  set document(
    title: if title == none { "CV " + name } else { title },
    author: if author == none { name } else { author },
  )
  set page(
    paper: "us-letter",
    margin: (left: 0.75in, right: 0.75in, top: 0.75in, bottom: 0.75in),
    footer: context text(size: 8pt)[
      Last updated: #date.display("[month repr:long] [day padding:none], [year]")
      #h(1fr)
      #counter(page).display()
    ],
  )
  set text(size: 11pt, lang: "en") // font: "New Computer Modern"
  set par(justify: true)
  show link: set text(fill: link-color)
  set list(marker: bullet, indent: 1em, body-indent: 0.6em, spacing: 0.8em)
  set enum(indent: 0.4em, body-indent: 0.5em, spacing: 0.8em)
  set grid(column-gutter: 0pt)

  // Header: name, then email (left) and website (right)
  text(size: 14.4pt, weight: "bold", name)
  v(-0.2em)
  block(width: 100%)[
    #if email != none { link("mailto:" + email, mono(email)) }
    #h(1fr)
    #if website != none { link(website, mono(website.replace(regex("^https?://"), ""))) }
  ]

  body
}

// ---------------------------------------------------------------------------
// Building blocks
// ---------------------------------------------------------------------------

// A section: bold title flush left (optionally with content right-aligned on
// the same line), body indented below it.
#let section(title, right: none, body) = {
  block(above: section-skip, below: 0.9em, width: 100%, sticky: true)[
    *#title*#if right != none [#h(1fr)#right]
  ]
  pad(left: body-indent, body)
}

// Bold sub-heading inside a section (e.g. "Peer-reviewed journal articles").
#let subsection(title) = block(above: 1em, below: 0.6em, sticky: true)[*#title*]

// One dated entry: body on the left, date right-aligned in a fixed-width
// column (so that all bodies share the same width, like the LaTeX tabular).
#let entry(date: none, body) = grid(
  columns: (1fr, date-width),
  body, align(right, date),
)

// Several bulleted, dated rows in one grid (used for students/projects).
// rows: ((body, date), (body, date), ...)
#let dated-rows(..rows) = grid(
  columns: (auto, 1fr, date-width),
  column-gutter: (0.6em, 0pt),
  row-gutter: 0.5em,
  ..rows.pos().map(r => (bullet, r.at(0), align(right, r.at(1)))).flatten(),
)

// Reverse-numbered list (LaTeX etaremune).
#let rev-enum(..items) = enum(reversed: true, ..items)
