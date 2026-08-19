# Curriculum Vitae

[![](https://img.shields.io/badge/CV-download-blue)](https://github.com/b-fg/CV.typ/releases/latest/download/main.pdf) [![CI](https://github.com/b-fg/CV.typ/workflows/CI/badge.svg)](https://github.com/b-fg/CV.typ/actions)

My CV written in [Typst](https://typst.app) (port of [b-fg/CV.tex](https://github.com/b-fg/CV.tex)). Download the [CV](https://github.com/b-fg/CV.typ/releases/latest/download/main.pdf) or build it locally:

```sh
make            # fetch Google Scholar metrics + typst compile -> build/main.pdf
make fetch=0    # reuse the cached metrics
make watch      # live preview (recompiles on save)
```

## Layout

| File | Purpose |
| --- | --- |
| `main.typ` | The CV content (sections, entries, which reference lists to show). |
| `main.bib` | All references: papers, proceedings, talks (`@bill`), grants (`@grant`), software (`@misc`). |
| `template/cv.typ` | Page layout and building blocks: `cv`, `section`, `subsection`, `entry`, `dated-rows`, `rev-enum`. |
| `template/bib.typ` | A small BibTeX reader and the reference formatting: `load-bib`, `bib-list`, `bib-select`, `format-entry`. |
| `get_scholar_data.py` | Writes `.scholar_cache/scholar_data.json` (citations, h-index, i10-index) which `main.typ` reads with `json()`. |

## Reference lists are generated from `main.bib`

Instead of citing every key by hand, a whole BibTeX entry type is listed in one line:

```typst
#let refs = load-bib(read("main.bib"))

#bib-list(refs, type: "article")                      // all @article, newest first, numbered N..1
#bib-list(refs, type: ("proceedings", "conference"))  // several types in one list
#bib-list(refs, type: "bill", exclude: ("talk3",))    // drop some keys
#bib-list(refs, keys: ("Font2024SmartSOD2D", "Weymouth2023WaterLily"), numbering: none)  // hand-picked, bulleted
```

- Ordering (`sort:`): by default a type list is sorted by **year only**, newest first, and *within a year your `main.bib` file order is kept* (stable sort), so you keep controlling the order by where you place an entry in the file. Other policies: `"date"` (year then month), `none` (pure file order), `"year-asc"`/`"date-asc"` (oldest first). Hand-picked `keys:` keep the given order.
- `numbering: none` gives a bullet list; otherwise a reverse-numbered `enum` (set `reversed: false` to count up).
- `bib-select(...)` returns the selected entries as data, and `format-entry(e)` formats a single one, if you need something custom.
- Formatting mirrors the `apalike-refs.bst` output of the LaTeX CV: `Authors (year). Title. Venue, vol(num):pages. (doi, eprint, url)`; per-type rules live in `template/bib.typ` (`_fmt-article`, `_fmt-inproceedings`, `_fmt-misc`, `_fmt-grant`, `_fmt-bill`, ...). Titles are printed as written in the `.bib` (no lower-casing).
- Field values may contain LaTeX-isms: nested braces, `\'{o}`-style accents, `--`/`---`, ``` ``quotes'' ```, `\&`, `~`, and inline `$math$` (translated to Typst math; unknown macros raise a compile error so they are easy to spot).

<!-- Why not Typst's built-in `bibliography()`? It cannot be split into per-type lists with their own numbering/formatting, and on this `.bib` its BibTeX importer silently mangles things the CV relies on: `year = {2026, submitted}` loses the "submitted", initials such as `G.D.` become `G.`, `@grant`/`@bill` entries render as `Title. (2026,).`, and the `eprint` links are dropped. Parsing the file ourselves keeps full control and stays transparent (it is ~150 lines of Typst). -->

## Workflow

- `main` only tracks sources. `build/`, `main.pdf` and `.scholar_cache/` are git-ignored.
- CI (on push, weekly, or manually) refreshes the Google Scholar metrics, compiles with Typst, and uploads `main.pdf` + `scholar_data.json` as assets of the rolling [`latest` release](https://github.com/b-fg/CV.typ/releases/latest). CI never commits to `main`, so a local clone never falls behind after pushing.
- Stable download link: <https://github.com/b-fg/CV.typ/releases/latest/download/main.pdf>.
- CI needs the `SERPAPI_API_KEY` repository secret (same as CV.tex). Locally the script scrapes Google Scholar and falls back to the cached JSON, and then to the JSON on the release.
