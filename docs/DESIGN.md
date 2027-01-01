# Design and build

How the site is put together, for changes to how it looks or works. To change what it says, see [EDITING.md](EDITING.md).

## Files

| Path | Holds |
|---|---|
| `eleventy.config.js` | Build settings: passthrough copy, YAML data, Markdown, filters, URLs |
| `lib/markdown.js` | Markdown settings and the `[[term]]` tooltip expansion |
| `lib/filters.js` | Template filters: `markdown`, `markdownInline`, `coauthors`, `longDate`, `newsByYear`, `canonicalUrl`, `absoluteUrl`, `personJsonLd`, `paperJsonLd`, `courseJsonLd`, `imageDimensions` |
| `lib/home-layout-css.js` | The home board layouts written as CSS |
| `lib/papers.js` | The paper list for paper pages, from `publications.yaml` |
| `src/_includes/layouts/` | Page layouts (Nunjucks) |
| `src/_includes/partials/` | Pieces shared by layouts |
| `src/assets/css/` | Stylesheet sources, bundled at build time |
| `src/assets/js/` | Browser scripts, ES modules without a bundler |
| `schemas/` | JSON Schemas for data files and page front matter |
| `scripts/` | Checks and comparison tools |
| `tests/urls.txt` | Every URL the site must keep |

The build writes `_site/`, which is not committed.

## URLs

Every page keeps the URL of the hand-written site it replaced: `src/research/index.md` becomes `/research/index.html`, `src/rocq-roll.md` becomes `/rocq-roll.html`. Files other than templates are copied to the same path. `tests/urls.txt` lists the URLs that must exist, and `npm run check` fails if one is missing. Add a line when you add a page; remove one only when a page is deliberately deleted.

The canonical URL of a page drops a trailing `index.html` (`https://aalok-thakkar.github.io/research/`). The sitemap uses the same form.

## Layouts

There are four designs. All extend `base.njk`, which writes the document, the head (`partials/head.njk`), the footer and page scripts.

- **Classic** (`classic.njk`, stylesheet `/assets/css/classic.css`): off-white page, Clark headings, a `::`-separated text footer. Used by course pages (`course.njk` and its children).
- **Kolam** (`kolam.njk`, stylesheet `/assets/css/kolam.css`): paper background, a kolam frame drawn around the title, a footer of coloured squares. Used by the section pages (research, publications, software, talks, teaching, contact) by Rocq & Roll (`short-course.njk`), by blog posts in `src/blogs/` (`post.njk`, titled by `heading`), by the 404 page (`not-found.njk`, titled "Error 404" with no frame), and by the paper pages (`paper.njk`): `src/publications/paper.njk` makes one page per entry of `publications.yaml` that has `authors`, from the list `lib/papers.js` builds. A page can replace the title in `{% block title %}`. Each sets `accent` in its front matter; `base.njk` writes it as `<body data-accent="...">`, and `kolam-elements.css` maps it to the section colour (`--page`).

- **Home** (`home.njk`, stylesheet `/assets/css/home.css`): boxes (name, intro, contact, and links to research, publications and teaching) on a pulli grid, with a kolam drawn between them by `assets/js/home/board.js`. The four layouts are in `assets/js/home/layouts.js` (`FULL_LAYOUT` from 1280 px, `WIDE_LAYOUT`, `MEDIUM_LAYOUT`, `NARROW_LAYOUT` below 600 px). `lib/home-layout-css.js` writes them into `home.css` as container queries, so the boxes are in place before any script runs and the page does not move as it loads; the script draws the kolam and moves the news into the news box in the full layout (otherwise the news sits below the board). Change a layout in `layouts.js` only. Box colours come from `data-colour`. Body text in the boxes (intro, contact, news) shares one size, `--text-body`. The kolam can be played (gates open and close on click, a ball rides the strand) only in the wide and full layouts, from 980 px. The kolam footer is shared with the section pages.
- **Public domain** (`public-domain.njk`, stylesheet `/assets/css/public-domain.css`): the Public Domain Day page, `src/public-domain-day-2027.md`. Its lists are in the front matter; each section's shape and colour come from its `id`. `assets/js/public-domain.js` draws the small playable kolam beside the title, from a fixed opening pattern.

Course layouts: `course.njk` (title, optional artwork, page body), `course-home.njk` (logistics and links tables), `course-page.njk` (heading above the artwork and a back link) and `course-lectures.njk` (schedule table from `partials/schedule-cage.njk`).

Content on every page sits in `<main id="content">`. Headings run h1 (page title), h2 (sections), h3 (news years).

## Head and metadata

`partials/head.njk` writes the title, description, canonical URL, Open Graph and Twitter tags, the favicon (`src/favicon.svg`, with `src/apple-touch-icon.png` rendered from it), the Work Sans stylesheet from Google Fonts (weights 300, 400, 500 and 700; a layout can set `fontWeights`, as the home page does) and the site stylesheet. `fonts.css` defines a stand-in for Work Sans, Arial scaled to its width, so text does not move when the font arrives. A page with `noindex: true` (the 404 page) gets a robots `noindex` tag instead of the canonical and preview tags, and is left out of `src/sitemap.njk`. The link-preview image is `site.preview` (1200 × 630, with its size read from the file); `scripts/preview-image.mjs` renders it from the built site's kolam frame, and is run by hand when the design changes. A layout can add to the head in `{% block head %}`. The home page also carries JSON-LD for a Person, built by `personJsonLd` from `site.yaml`; paper pages carry Google Scholar `citation_*` tags (`partials/paper-meta.njk`) and JSON-LD for a ScholarlyArticle or Thesis; a course home whose directory data gives `code` and `institution` carries JSON-LD for a Course.

## CSS

`src/assets/css/bundles.11ty.js` builds four stylesheets (classic, kolam, public-domain, and home, which is `fonts.css`, `palette.css`, `home.css` and the layout rules from `lib/home-layout-css.js`), wrapping each source file in a cascade layer and minifying with lightningcss. Layers, from weakest to strongest:

| Layer | Files |
|---|---|
| `tokens` | `fonts.css`: the Work Sans stand-in; `tokens.css`: Clark font face, colours (light and dark), spacing, widths, reduced motion |
| `base` | `base.css`: reset, page grid, typography, links, images |
| `theme-elements` | `palette.css`: kolam palette and `data-accent` colours; `kolam-elements.css`: element styles (kolam only) |
| `components` | `components.css`, `publications.css`: shared components and the phone layout |
| `pages` | `pages.css`: single pages; `post.css`: blog posts (kolam only) |
| `theme` | `kolam-theme.css`: kolam overrides of components, the title frame (kolam only) |

A later layer wins over an earlier one whatever the selector, so a kolam override does not need a stronger selector. Colours and sizes belong in `tokens.css` (or the kolam palette in `kolam-elements.css`) as custom properties; components use the properties. Text colours must keep a contrast of at least 4.5:1 against their background (`npm run lighthouse` checks this).

## Scripts

- `assets/js/kolam/`: the kolam frame around section titles, and the geometry, gates and ball the home board shares. `geometry.js` (grid, loops, SVG, drawing in), `gates.js` (gate positions, seeded random), `ball.js` (the moving dot), `frame.js` (setup and events). Clicking between two dots opens or closes a gate. The drawing is decorative and `aria-hidden`; it stays still under reduced motion.
- `assets/js/quote-404.js`: rotates the couplets from `quotes404.yaml`, which the 404 layout embeds as JSON.

- `assets/js/home/board.js`: the home page board (layouts, boxes, colours of loops by box, hover, news placement).
- `assets/js/public-domain.js`: the small kolam on the Public Domain Day page (opening pattern, colours of loops by section, hover), with the same geometry, gates and ball.

Pages work without JavaScript apart from the kolam frame, the Public Domain Day kolam, the 404 quotes and the home board. The home page adds a `js` class to `<html>` with a one-line inline script; without it, `home.css` shows the boxes as a plain grid with the news below. The footer is plain HTML.

## Templates and Markdown

- Nunjucks escapes values by default; `| safe` is used only on HTML produced by the Markdown filters or by JSON encoding.
- `lstripBlocks` is on, so a `{% tag %}` on its own line leaves no indentation behind. `trimBlocks` is off: it removes newlines that separate words.
- Markdown allows HTML, has no indented code blocks (so indented HTML stays HTML), and adds `target="_blank" rel="noopener"` to `http(s)` links.
- Image width and height come from the file at build time (`imageDimensions`), so the page does not shift as images load.

## Checks

`npm run check` runs, in order:

1. ESLint on browser and build scripts.
2. `scripts/check-content.mjs`: data files against `schemas/`, page front matter (layout and description required), and no style attributes, presentational tags, scripts or unlisted classes in content. Allowed classes are in `ALLOWED_CLASSES`.
3. `scripts/check-urls.mjs`: every URL in `tests/urls.txt` exists in `_site`, and no `.md`, `.tex`, notes or template sources are published.
4. `scripts/validate-html.mjs`: html-validate on every page (`.htmlvalidate.json`: the recommended rules, long titles allowed).
5. `scripts/lint.py`: site-specific checks on the built pages.

CI (`.github/workflows/site.yml`) runs the build and these checks, then lychee on internal links (blocking) and external links (reported only), and deploys `_site` to GitHub Pages from `main`.

Tools for design changes, run by hand:

- `npm run lighthouse [url ...]`: Lighthouse SEO, accessibility and best practices on the built site; fails below 95.
- `node scripts/screens.mjs <oldDir> <newDir> [filter]`: full-page screenshots of two builds at 1280 and 390 px, light and dark, with a pixel diff for each pair in `tmp/screens/`. Build the old version in a git worktree to get `<oldDir>`.
- `node scripts/style-parity.mjs <oldDir> <newDir> [filter]`: compares the computed style and box of every element.
- `node scripts/offsets.mjs`: reports where two builds of a page first differ vertically.
- `npm run baseline && npm run parity`: text, links and images of every page against the hand-written site (tag `static-final`), with accepted differences in `tests/parity-allow.yaml`. Used for the move to Eleventy; it no longer runs in CI.

## History

- Tag `classic-2026-12`: the hand-written site before the kolam design. `git show classic-2026-12:index.html` shows a file from it.
- Tag `static-final`: the last hand-written version, the baseline for the move to Eleventy (December 2026). All 88 images, PDFs and other files the build keeps from it are byte-identical.
