# Classic design (until December 2026)

The site as it stood at commit `9fb4ead` (4 December 2026), before the move to the kolam design of `kolam-page.html`. The git tag `classic-2026-12` points at that commit. To see or restore any file from it:

```bash
git show classic-2026-12:index.html
git checkout classic-2026-12 -- webpage_files/style.css webpage_files/footer.html
```

## Pages

- `index.html`: home page. Portrait on the left (`.left`), description and news on the right (`.right`). The previous description is kept in an HTML comment above the current one.
- `research/`, `publications/`, `software/`, `talks/`, `teaching/`, `grants/`, `contact/`: one `index.html` each.
- `teaching/<term>/<course>/`: course pages (lectures, calendar, assignments). Titles follow `Aalok Thakkar: <Course> (<Term>): <Page>`.
- `rocq-roll.html`, `talks/unlecture.html`, `404.html`: single pages.
- `kolam-page.html`: draft of the new home page (`noindex`), not linked from the site.

## Shared files

- `webpage_files/style.css`: the one stylesheet. Work Sans for body text, Clark (`webpage_files/fonts/`) for headings. Off-white background, near-black text, a dark navy accent. Has a dark-mode palette under `prefers-color-scheme: dark`.
- `webpage_files/footer.html`: the footer, fetched into `<div id="footer">` by a short script at the bottom of every page. Links separated by `::`.
- `webpage_files/artwork/`: one painting per section page, shown with `class="section-artwork"` (at most 720 by 280 pixels) and a `figcaption`.

## Layout

- `#content` is a two-column grid on the home page. `#content.single` (720 px) and `#content.single-wide` (1100 px) are one column for the other pages.
- `h1` spans the grid and is centred. Section pages use `Aalok Thakkar: <strong>Section</strong>`.
- Below 768 px everything stacks into one column and tables scroll sideways.

## Components

- News: `<h4 class="news-year">` per year, then `<p class="news-item"><span class="news-month">Mon</span> ...</p>`, newest first. Older items go in a `<details class="news-archive">` block. A full archive is in `NEWS-ARCHIVE.md` (git-ignored).
- Boxes: `.research-grid` holds `.research-cell` boxes, two per row, each with `<h3 class="section-title">` and a paragraph. Used on research, software and rocq-roll.
- Tables: `<table class="cage">` for course schedules, with centred `<th colspan>` rows as group headers.
- Tooltips: `<span class="tooltip">term<span class="tooltiptext">...</span></span>`.
- Grants page: its own block at the end of `style.css` (`.grants-page`, `.view-switch`, audience colours), driven by `grants/grants.js`.

## Checks

- `python3 lint.py` must report 0 issues (also run in CI, `.github/workflows/ci.yml`).
- CI also runs lychee on external links; failures there do not block the build.
