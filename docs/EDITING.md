# Editing the site

The site is built by [Eleventy](https://www.11ty.dev/) from `src/`. Content lives in data files (`src/_data/`) and page files (`src/**/*.md`); the design lives in `src/_includes/` and `src/assets/`. To change what the site says, edit only the content files below. For how pages look, see [DESIGN.md](DESIGN.md).

## Run it locally

```bash
npm ci
```

```bash
npm run serve
```

The site is then at http://localhost:8765 and rebuilds on every save. Before committing:

```bash
npm run build && npm run check
```

`npm run check` fails if a data file does not match its schema in `schemas/`, if content carries design markup, if an old URL disappeared, if a page has invalid HTML, or if a private file (Markdown, LaTeX, notes) would be published.

## Writing content

- Text fields are Markdown: `*italic*`, `**bold**`, `[text](https://...)`. Links to other sites open in a new tab automatically.
- `[[term]]` shows a tooltip with the definition of `term` from `src/_data/glossary.yaml`; `[[shown text|term]]` shows different text. A term missing from the glossary stops the build.
- YAML values that contain `: ` or start with `[`, `*`, `'` or `"` must be quoted: `- "MA 208: Proofs and Programs"`.
- Dates are written as text: news `date: 2027-01`.
- No inline styles, `<font>`, `<script>` or classes in content. The one allowed class is `bold-text`. Anything else is a design change.

## What to edit

| To change | Edit |
|---|---|
| News on the home page | `src/_data/news.yaml` |
| Home page intro, Gujarati name | front matter of `src/index.md` |
| Research page | `src/_data/research.yaml` |
| Publications | `src/_data/publications.yaml`; coauthor home pages in `src/_data/people.yaml` |
| Software | `src/_data/software.yaml` |
| Talks | `src/_data/talks.yaml`; slides in `src/talks/slides/` |
| Teaching page | `src/_data/courses.yaml` |
| A course's pages | `src/teaching/<term>/<course>/` |
| Contact links and bio | `src/contact/index.md`; the third-person bio in `src/contact/bio.txt` |
| Email address, site URL | `src/_data/site.yaml` |
| Search-engine profile (job title, affiliations, profile links) | `person` in `src/_data/site.yaml` |
| Footer links | `src/_data/nav.yaml` |
| Tooltip definitions | `src/_data/glossary.yaml` |
| 404 couplets | `src/_data/quotes404.yaml` |
| Rocq & Roll page | `src/rocq-roll.md` |
| Public Domain Day page | `src/public-domain-day-2027.md`: lists in the front matter, intro below it |
| Blog post | `src/blogs/<name>.md` (layout `layouts/post.njk`, `contentClass: single post`; drop `noindex: true` to publish). Math is LaTeX: `$x^2$` inline, and a display block between lines that read `$$`. A margin note is `^[text]`, written right after the word it annotates. Sanskrit in Devanagari goes in `<span lang="sa">...</span>`. A post written as a PDF sets `pdf: /blogs/<name>.pdf` and keeps the PDF next to the post; the page then opens the PDF directly, and its text is shown only if the redirect fails. The Ramanujan–Nagell essay's LaTeX source is in `writing/ramanujan-nagell/`; after rebuilding, copy the PDF to `src/blogs/`. |
| CV | LaTeX in `cv/`; copy the built PDF to `src/webpage_files/aalok_cv.pdf` |

Every page has a `description` in its front matter (20 to 160 characters). Search engines and link previews show it.

### News

Newest first. Each item has a month and Markdown text:

```yaml
- date: 2027-01
  text: I will present our paper “Bhartrhari’s Limitation Theorem” at [ICLA 2027](https://conf.researchr.org/home/icla-2027).
```

Items are grouped by year. Add `archived: true` to any item of a year to fold that whole year into a collapsed block.

### Publications

Entries sit under sections (Conference Publications, Journal Publications, ...), newest first. Each section has a `kind` (`conference`, `journal`, `workshop`, `thesis`, `report` or `opinion`), which picks the Google Scholar tags on its papers' pages.

```yaml
- title: The Trust a Protocol Needs
  authors: [Bhumika Mittal, Aalok Thakkar]  # everyone, in the paper's order; gives the paper its own page
  slug: the-trust-a-protocol-needs      # optional page name; made from the title if left out
  venue: { name: ICISS 2026, url: https://iciss.in/ }
  details: 4, 51 (2021)                 # optional, e.g. journal volume and pages
  award: Best Paper Award               # optional
  with: [Bhumika Mittal]                # coauthors, by name
  links:                                # optional, shown in this order
    - { type: arxiv, url: https://arxiv.org/abs/2610.09730 }
  abstract: Markdown text               # optional, shown in a fold
  bibtex: |                             # optional, shown in a fold
    @inproceedings{...}
```

Link types: `pdf`, `arxiv`, `doi`, `link`, `slides`, `code`, `app`, `mirror`, `talk`. A coauthor listed in `people.yaml` is linked to their home page; add a line there (`Name: https://...`) to link a new coauthor everywhere. PDFs go under `src/publications/publications/`.

An entry with `authors` gets a page at `/publications/<slug>.html`, and its title on the list links there. The page carries the tags Google Scholar reads, so `authors` must name everyone in the order the paper does, including Aalok Thakkar, and the same coauthors as `with`. The year comes from `details` or the venue name; for a journal, `details` reads `volume[:issue], pages (year)`, as in `125:8, 745-749 (2018)` or, for a double issue, `46:1-2, 35-62 (2024)`. The build stops with a message if any of this does not hold, or if two papers get the same page name (give one a `slug`). Add the new page's URL to `tests/urls.txt`.

### Talks and software

```yaml
# talks.yaml, newest first; url is the slides or video, if any
- title: How Often Does Your Program Fail?
  url: /talks/slides/ATVA-2026.pdf
  where: ATVA 2026, HKUST, Hong Kong
  when: December 2026

# software.yaml, under a group
- name: DiagonaLean
  url: https://github.com/DiagonaLean/DiagonaLean
  description: Markdown text.
```

### Teaching page

`courses.yaml` has `current` (the term shown first and its courses, as Markdown lines) and `all` (every course with its offerings). An offering with a `url` links to its course pages:

```yaml
- code: CS-2212-1
  title: Data Structures and Algorithms
  offerings:
    - { term: Monsoon 2026, url: /teaching/monsoon2026/dsa/index.html }
```

### Course pages

Each offering is a folder, for example `src/teaching/monsoon2026/dsa/`:

- `dsa.11tydata.yaml` (named after the folder): `course: { title, term }`, shared by every page in the folder. Page titles become `Aalok Thakkar: <title> (<term>): <page>`.
- `index.md` with `layout: layouts/course-home.njk`: `logistics` (rows of `[label, Markdown]`), `links` (`{ label, url }`), optional `artwork` (`src`, `alt`, `caption`, `width`), then any Markdown body.
- `lectures.md` with `layout: layouts/course-lectures.njk`: `pageName`, `heading`, `intro`, and `schedule` with `columns` (a label, or `{ label, class }`) and `groups` (each a `label` and `rows`, one list of cells per row).
- Other pages with `layout: layouts/course-page.njk`: `pageName`, `heading`, optional `artwork`, and a Markdown body. Each gets a "back to course" link.
- Images and PDFs sit in the same folder and are linked as `./file.pdf`.

To start a new offering, copy a folder, rename the data file to match, and add the offering to `courses.yaml`.

### Files

PDFs, images and other files placed anywhere in `src/` (outside `_data`, `_includes` and `assets`) are published at the same path: `src/talks/slides/x.pdf` is `/talks/slides/x.pdf`. Give every image an `alt` text.

## Publishing

Push to `main`. GitHub Actions builds the site, runs the checks and internal link check, and deploys to GitHub Pages only if they pass. A pull request to `main` runs the same checks without deploying. External links are checked too, but broken ones only show as a warning.

`NEWS-ARCHIVE.md`, `tasks/` and `tmp/` are local and git-ignored.
