// template/bib.typ — a small BibTeX reader and the CV reference formatting.
//
// Why not Typst's built-in bibliography()?  The CV needs the entries grouped
// by *type* (articles, proceedings, talks, grants, ...), each group numbered
// in reverse, with its own formatting and "(doi, eprint, url)" link trailer,
// and it uses non-standard entry types (@bill, @grant, @proceedings) and
// fields like `year = {2026, submitted}`.  That is awkward to impossible with
// CSL, and bibliography() cannot be split into per-type lists.  So main.bib
// is parsed here into plain data (an array of (type, key, fields) dicts), and
// bib-list() turns a selection of it into an enum/list.  Looping over every
// @article is then a one-liner in main.typ instead of one \bibentry per key.
//
// Public API
//   load-bib(src)                 parse a .bib file's contents (a string)
//   bib-list(entries, ...)        list entries of a type (or given keys)
//   format-entry(entry)           the formatted reference for one entry
//   rich(s) / plain(s)            LaTeX-ish string -> content / plain text
//
// Supported in field values: nested braces, \'{o}-style accents, --/---,
// ``quotes'', \&, ~, and inline $math$ (translated to Typst math).

// ---------------------------------------------------------------------------
// LaTeX-flavoured strings -> text
// ---------------------------------------------------------------------------

#let _accents = (
  "'": "\u{301}", "`": "\u{300}", "^": "\u{302}", "\"": "\u{308}", "~": "\u{303}",
  "=": "\u{304}", ".": "\u{307}", "u": "\u{306}", "v": "\u{30C}", "H": "\u{30B}",
  "c": "\u{327}", "k": "\u{328}", "r": "\u{30A}", "d": "\u{323}", "b": "\u{331}",
)
#let _specials = (
  "ss": "ß", "ae": "æ", "AE": "Æ", "oe": "œ", "OE": "Œ", "aa": "å", "AA": "Å",
  "o": "ø", "O": "Ø", "l": "ł", "L": "Ł", "i": "ı", "j": "ȷ",
)

// Plain-text conversion of a LaTeX-ish string *without* math handling.
#let _detex(s) = {
  let t = s
  // \'{o}  \'o  {\'a}   (symbol accents)
  t = t.replace(regex("\\\\(['`^\"~=.])\\{?([A-Za-z])\\}?"), m => m.captures.at(1) + _accents.at(m.captures.at(0)))
  // \v{s}  \c{c}  \v s   (letter accents)
  t = t.replace(regex("\\\\([uvHckrdb])(?:\\{([A-Za-z])\\}| +([A-Za-z]))"), m => {
    let letter = if m.captures.at(1) != none { m.captures.at(1) } else { m.captures.at(2) }
    letter + _accents.at(m.captures.at(0))
  })
  // \ss \ae \o \i ...
  t = t.replace(regex("\\\\(ss|ae|AE|oe|OE|aa|AA|o|O|l|L|i|j)(?:\\{\\}|\\b)"), m => _specials.at(m.captures.at(0)))
  // \emph{x} \textit{x} \textbf{x} \texttt{x} \url{x}  -> x   (plain text only)
  t = t.replace(regex("\\\\(?:emph|textit|textbf|texttt|textrm|textsc|url)\\{([^{}]*)\\}"), m => m.captures.at(0))
  t = t.replace("---", "\u{2014}").replace("--", "\u{2013}")
  t = t.replace("``", "\u{201C}").replace("''", "\u{201D}")
  t = t.replace("\\&", "&").replace("\\%", "%").replace("\\_", "_").replace("\\#", "#")
  t = t.replace("\\,", "\u{2009}").replace("\\ ", " ").replace("~", "\u{A0}")
  t = t.replace("{", "").replace("}", "")
  t.normalize(form: "nfc")
}

// LaTeX math macros whose Typst name differs (anything not listed is used
// as-is without the backslash: \alpha -> alpha, \sqrt -> sqrt, ...).
#let _math-macros = (
  // LaTeX's default greek shapes vs Typst's
  phi: "phi.alt", varphi: "phi", epsilon: "epsilon.alt", varepsilon: "epsilon",
  vartheta: "theta.alt", varrho: "rho.alt", varsigma: "sigma.alt", varpi: "pi.alt", varkappa: "kappa.alt",
  // operators and symbols
  infty: "oo", cdot: "dot.op", le: "<=", leq: "<=", ge: ">=", geq: ">=", ne: "!=", neq: "!=",
  sim: "tilde.op", simeq: "tilde.eq", partial: "diff", ldots: "dots", cdots: "dots.c",
  pm: "plus.minus", mp: "minus.plus", to: "->", rightarrow: "->", leftarrow: "<-", Rightarrow: "=>",
  left: "", right: "", quad: "quad", qquad: "wide", ",": "thin", ";": "med", "!": "", " ": "space",
)

// LaTeX math source -> Typst math source (best effort; unknown macros will
// surface as a Typst error, which is the intended way to notice them).
#let _tex-math(m) = {
  let t = m
  // \frac{a}{b} -> (a)/(b);  \mathrm{Re} -> upright("Re");  \mathbf{x} -> bold("x")
  t = t.replace(regex("\\\\frac\\{([^{}]*)\\}\\{([^{}]*)\\}"), m => "(" + m.captures.at(0) + ")/(" + m.captures.at(1) + ")")
  t = t.replace(regex("\\\\(mathrm|text|textrm|textup)\\{([^{}]*)\\}"), m => "upright(\"" + m.captures.at(1) + "\")")
  t = t.replace(regex("\\\\(mathbf|boldsymbol|bm)\\{([^{}]*)\\}"), m => "bold(\"" + m.captures.at(1) + "\")")
  t = t.replace(regex("\\\\(mathit|textit)\\{([^{}]*)\\}"), m => "italic(\"" + m.captures.at(1) + "\")")
  // Tokens: the calls generated above (kept verbatim), \macros, letter runs, the rest.
  t.matches(regex("(?:upright|bold|italic)\\(\"[^\"]*\"\\)|\\\\[A-Za-z]+|\\\\.|[A-Za-z]+|[^A-Za-z\\\\]+")).map(t => {
    let s = t.text
    if s.contains("(\"") { s }                         // upright("Re") etc. from the rules above
    else if s.starts-with("\\") {
      let name = s.slice(1)
      " " + _math-macros.at(name, default: name) + " "  // \phi -> phi.alt, \alpha -> alpha
    } else if s.match(regex("^[A-Za-z]+$")) != none and s.len() >= 2 {
      "italic(\"" + s + "\")"                          // Re -> italic("Re"), as LaTeX prints it
    } else {
      s.replace("{", "(").replace("}", ")")            // x^{2} -> x^(2)
    }
  }).join("")
}

// A LaTeX-ish string as content: text with accents/dashes resolved and
// $...$ segments rendered as Typst math.
#let rich(s) = {
  if s == none { return none }
  let protected = s.replace("\\$", "\u{E000}")
  let parts = protected.split("$")
  let out = ()
  for (i, p) in parts.enumerate() {
    if calc.even(i) {
      if p != "" { out.push(_detex(p).replace("\u{E000}", "$")) }
    } else {
      out.push(eval(_tex-math(p), mode: "math"))
    }
  }
  out.join()
}

// A LaTeX-ish string as plain text (math kept as its source, braces dropped).
#let plain(s) = if s == none { none } else { _detex(s.replace("$", "")) }

// ---------------------------------------------------------------------------
// BibTeX parsing
// ---------------------------------------------------------------------------

// Field values: {nested {up to {three {levels}}}}, "quoted", or bare words.
#let _field-re = regex("([A-Za-z][A-Za-z0-9_:-]*)\\s*=\\s*(?:\\{((?:[^{}]|\\{(?:[^{}]|\\{(?:[^{}]|\\{[^{}]*\\})*\\})*\\})*)\\}|\"([^\"]*)\"|([^,\\s}]+))")
// Entry headers at the start of a line: @type{key,
#let _entry-re = regex("(?m)^\\s*@([A-Za-z]+)\\s*\\{\\s*([^,\\s]+)\\s*,")

// Parse the contents of a .bib file into an array of
//   (type: "article", key: "Font2019", fields: (author: "...", ...))
// Field names are lower-cased; values are the raw strings from the file.
#let load-bib(src) = {
  let heads = src.matches(_entry-re)
  let entries = ()
  for (i, h) in heads.enumerate() {
    let kind = lower(h.captures.at(0))
    if kind in ("comment", "string", "preamble") { continue }
    let end = if i + 1 < heads.len() { heads.at(i + 1).start } else { src.len() }
    let body = src.slice(h.end, end)
    let fields = (:)
    for m in body.matches(_field-re) {
      let value = m.captures.slice(1).find(v => v != none)
      fields.insert(lower(m.captures.at(0)), if value == none { "" } else { value.trim() })
    }
    entries.push((type: kind, key: h.captures.at(1), fields: fields))
  }
  entries
}

// ---------------------------------------------------------------------------
// Names and small helpers
// ---------------------------------------------------------------------------

#let _get(e, k) = {
  let v = e.fields.at(k, default: none)
  if v == none or v.trim() == "" { none } else { v }
}

#let _months = ("jan": 1, "feb": 2, "mar": 3, "apr": 4, "may": 5, "jun": 6,
                "jul": 7, "aug": 8, "sep": 9, "oct": 10, "nov": 11, "dec": 12)

#let year-of(e) = {
  let y = _get(e, "year")
  let m = if y == none { none } else { y.match(regex("\\d{4}")) }
  if m == none { 0 } else { int(m.text) }
}
#let month-of(e) = {
  let m = _get(e, "month")
  if m == none { 0 } else {
    let k = lower(m.trim()).slice(0, calc.min(3, m.trim().len()))
    _months.at(k, default: if m.match(regex("^\\d+$")) != none { int(m) } else { 0 })
  }
}

// "Gabriel D. Weymouth" -> "G.D.";  "Jean-Pierre" -> "J.-P.";  "G.D." stays.
#let _initials(first) = {
  first.split(regex("\\s+")).filter(t => t != "").map(tok => {
    if tok.contains(".") { tok }
    else { tok.split("-").map(p => p.clusters().first() + ".").join("-") }
  }).join("")
}

// Accepts "Last, First" and "First Last" (with lowercase von-parts: "W. de Jong").
#let _parse-name(n) = {
  let n = n.trim()
  if n == "others" { return (last: "others", first: "") }
  if n.contains(",") {
    let parts = n.split(",")
    return (last: parts.at(0).trim(), first: parts.slice(1).join(",").trim())
  }
  let toks = n.split(regex("\\s+")).filter(t => t != "")
  if toks.len() == 1 { return (last: toks.at(0), first: "") }
  let i = toks.len() - 1
  while i > 1 and toks.at(i - 1).match(regex("^\\p{Ll}")) != none { i -= 1 }
  (last: toks.slice(i).join(" "), first: toks.slice(0, i).join(" "))
}

#let _name-str(p) = if p.first == "" { p.last } else { p.last + ", " + _initials(p.first) }

// "Montalà, R., Font, B., and Rodriguez, I."  /  "A and B"  /  "A, B, et al."
#let format-authors(s) = {
  if s == none { return none }
  let names = plain(s).split(regex("\\s+and\\s+")).map(_parse-name)
  let etal = names.len() > 0 and names.last().last == "others"
  if etal { names = names.slice(0, names.len() - 1) }
  let strs = names.map(_name-str)
  let out = if strs.len() == 0 { "" }
    else if strs.len() == 1 { strs.at(0) }
    else if etal { strs.join(", ") }
    else if strs.len() == 2 { strs.at(0) + " and " + strs.at(1) }
    else { strs.slice(0, strs.len() - 1).join(", ") + ", and " + strs.last() }
  if etal { out + ", et al." } else { out }
}

// ---------------------------------------------------------------------------
// Entry formatting (mirrors the output of apalike-refs.bst used by CV.tex)
// ---------------------------------------------------------------------------

// Monospace, as LaTeX \texttt: used for the "(doi, eprint, url)" trailer
// (and re-exported for the email/website links in the CV header).
#let mono(body) = text(font: "DejaVu Sans Mono", size: 0.85em, body)

#let _links(e) = {
  let items = ()
  let doi = _get(e, "doi")
  if doi != none {
    items.push(link(if doi.starts-with("http") { doi } else { "https://doi.org/" + doi }, mono[doi]))
  }
  for k in ("eprint", "url") {
    let v = _get(e, k)
    if v != none { items.push(link(v, mono(k))) }
  }
  if items.len() == 0 { none } else { [(#items.join([, ]))] }
}

// Blocks are joined with ". " (no trailing period), like the .bst output.
// A block is (content, add-period) so that a title ending in "?" or "!" is
// not followed by a period.
#let _ends-punct(s) = s.trim().match(regex("[.?!]$")) != none
#let _b(c) = if c == none { none } else { (c, true) }
#let _title(e) = { let t = _get(e, "title"); if t == none { none } else { (rich(t), not _ends-punct(plain(t))) } }
#let _assemble(..parts) = {
  let ps = parts.pos().filter(p => p != none)
  let out = ()
  for (i, p) in ps.enumerate() {
    out.push(p.at(0))
    if i < ps.len() - 1 { out.push(if p.at(1) { [. ] } else { [ ] }) }
  }
  out.join()
}
#let _csv(..items) = {
  let xs = items.pos().filter(x => x != none)
  if xs.len() == 0 { none } else { xs.join([, ]) }
}

#let _authors-year(e) = {
  let a = format-authors(_get(e, "author"))
  let y = plain(_get(e, "year"))
  if a != none and y != none { [#a (#y)] }
  else if a != none { [#a] }
  else if y != none { [(#y)] }
  else { none }
}

#let _pages(e, prefix: true) = {
  let p = _get(e, "pages")
  if p == none { return none }
  let p = plain(p).replace(regex("(\\d)-(\\d)"), m => m.captures.at(0) + "\u{2013}" + m.captures.at(1))
  if not prefix { return p }
  if p.contains("\u{2013}") or p.contains(",") { "pages " + p } else { "page " + p }
}

// journal, vol(num):pages
#let _journal(e) = {
  let j = _get(e, "journal")
  if j == none { return none }
  let vol = plain(_get(e, "volume"))
  let num = plain(_get(e, "number"))
  let pages = _pages(e, prefix: false)
  let vnp = if vol != none {
    vol + (if num != none { "(" + num + ")" } else { "" }) + (if pages != none { ":" + pages } else { "" })
  } else { pages }
  [#emph(rich(j))#if vnp != none [, #vnp]]
}

#let _fmt-article(e) = _assemble(
  _b(_authors-year(e)), _title(e), _b(_journal(e)), _b(rich(_get(e, "note"))), _b(_links(e)),
)

// Also used for @proceedings and @conference (as in apalike-refs.bst).
#let _fmt-inproceedings(e) = {
  let vol = plain(_get(e, "volume"))
  let num = plain(_get(e, "number"))
  let series = _get(e, "series")
  let booktitle = _get(e, "booktitle")
  let bvolume = if vol != none { [volume #vol#if series != none [ of #emph(rich(series))]] } else { none }
  let number-series = if vol != none { none }
    else if num != none { [number #num#if series != none [ in #rich(series)]] }
    else if series != none { rich(series) } else { none }
  let in-block = _csv(
    if booktitle != none { [In #emph(rich(booktitle))] } else { none },
    bvolume, number-series, _pages(e), rich(_get(e, "address")),
  )
  _assemble(
    _b(_authors-year(e)), _title(e), _b(in-block),
    _b(_csv(rich(_get(e, "organization")), rich(_get(e, "publisher")))),
    _b(rich(_get(e, "note"))), _b(_links(e)),
  )
}

#let _fmt-misc(e) = _assemble(
  _b(_authors-year(e)), _title(e), _b(rich(_get(e, "howpublished"))), _b(rich(_get(e, "note"))), _b(_links(e)),
)

#let _fmt-grant(e) = {
  let how = rich(_get(e, "howpublished"))
  let y = plain(_get(e, "year"))
  _assemble(
    _title(e),
    _b(if how != none and y != none { [#how (#y)] } else if how != none { how } else if y != none { [(#y)] } else { none }),
    _b(rich(_get(e, "note"))), _b(_links(e)),
  )
}

#let _fmt-bill(e) = {
  let t = rich(_get(e, "title"))
  let y = plain(_get(e, "year"))
  _assemble(
    _b(if t != none and y != none { [#t (#y)] } else if t != none { t } else { [(#y)] }),
    _b(rich(_get(e, "note"))), _b(_links(e)),
  )
}

#let _fmt-thesis(e) = _assemble(
  _b(_authors-year(e)), _title(e),
  _b(_csv(rich(_get(e, "type")), rich(_get(e, "school")), rich(_get(e, "address")))),
  _b(rich(_get(e, "note"))), _b(_links(e)),
)

#let _fmt-generic(e) = _assemble(
  _b(_authors-year(e)), _title(e),
  _b(_csv(
    if _get(e, "booktitle") != none { [In #emph(rich(_get(e, "booktitle")))] } else { none },
    if _get(e, "journal") != none { emph(rich(_get(e, "journal"))) } else { none },
    rich(_get(e, "publisher")),
  )),
  _b(rich(_get(e, "howpublished"))), _b(rich(_get(e, "note"))), _b(_links(e)),
)

#let _formatters = (
  article: _fmt-article,
  inproceedings: _fmt-inproceedings,
  proceedings: _fmt-inproceedings,
  conference: _fmt-inproceedings,
  incollection: _fmt-inproceedings,
  misc: _fmt-misc,
  grant: _fmt-grant,
  bill: _fmt-bill,
  thesis: _fmt-thesis,
  phdthesis: _fmt-thesis,
  mastersthesis: _fmt-thesis,
)

// The formatted reference of one entry (content).
#let format-entry(e) = (_formatters.at(e.type, default: _fmt-generic))(e)

// ---------------------------------------------------------------------------
// Lists
// ---------------------------------------------------------------------------

// Select entries by type(s) or by explicit keys.
//   type:    a type string or an array of types, e.g. ("proceedings", "conference")
//   keys:    explicit keys (kept in the given order unless sort is set)
//   exclude: keys to drop
//   sort:    how to order the selection:
//              "year"  newest year first; within a year the .bib file order is
//                      kept (the sort is stable), so you still control the order
//                      by where you put an entry in main.bib  [default for type:]
//              "date"  like "year" but also by month (newest first) when given
//              none    plain .bib file order  [default for keys:]
//              "year-asc" / "date-asc"  oldest first
#let bib-select(entries, type: none, keys: none, exclude: (), sort: auto) = {
  let sel = if keys != none {
    keys.map(k => {
      let e = entries.find(e => e.key == k)
      assert(e != none, message: "bib key not found: " + k)
      e
    })
  } else {
    let types = if std.type(type) == array { type } else { (type,) }
    entries.filter(e => e.type in types)
  }
  sel = sel.filter(e => e.key not in exclude)
  let sort = if sort == auto { if keys != none { none } else { "year" } } else { sort }
  let date(e) = year-of(e) * 100 + month-of(e)
  if sort == "year" { sel.sorted(key: e => -year-of(e)) }          // stable: file order within a year
  else if sort == "year-asc" { sel.sorted(key: year-of) }
  else if sort == "date" { sel.sorted(key: e => -date(e)) }
  else if sort == "date-asc" { sel.sorted(key: date) }
  else if sort == none { sel }
  else { panic("bib-select: unknown sort '" + repr(sort) + "'") }
}

// A numbered (by default reverse-numbered, like etaremune) or bulleted list
// of formatted entries.  numbering: none gives a bullet list.
#let bib-list(entries, type: none, keys: none, exclude: (), sort: auto,
              numbering: "1.", reversed: true, ..list-args) = {
  let sel = bib-select(entries, type: type, keys: keys, exclude: exclude, sort: sort)
  let items = sel.map(format-entry)
  if items.len() == 0 { return none }
  if numbering == none { list(..list-args, ..items) }
  else { enum(numbering: numbering, reversed: reversed, ..list-args, ..items) }
}
