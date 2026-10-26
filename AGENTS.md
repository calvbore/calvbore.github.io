# cqb-blog

Personal blog at `cqb.github.io` built with a Python/pandoc static site generator (adapted from [vbuterin/blogmaker](https://github.com/vbuterin/blogmaker)) served via GitHub Pages.

## Adding a post

1. Write markdown in Obsidian (or any editor) with YAML frontmatter.
2. Drop the `.md` file into `posts/slug.md` — date is read from the `date` field in frontmatter, OR copy it over with `./sync_posts.sh` from the vault folder configured in `vault.local` (see `vault.local.example`; the config is gitignored).
3. Run `python3 publish.py` to regenerate `index.html`, category pages, and `feed.xml`, then commit everything and push to `main`.

`./publish-from-vault.sh` does steps 2–3 in one go (sync then build).

Do **not** edit generated files (`index.html`, `feed.xml`, category `.html` files, or post `.html` files) by hand — they are overwritten on every build.

## Post format

```yaml
---
title: My Post Title
date: YYYY-MM-DD
categories: [category1, category2]
---
```

- `title`, `date`, `categories` are required.
- Categories are lowercased and become category pages automatically.
- `icon` is optional (defaults to site icon from `config.yml`).
- Body is standard markdown.

## Key files

| Path | Source or generated? | Purpose |
|---|---|---|
| `posts/` | Source | Markdown posts (your input) |
| `publish.py` | Source | Build script — reads frontmatter, runs pandoc, outputs HTML |
| `serve.sh` | Source | Build + local server script (runs publish.py then http.server) |
| `sync_posts.sh` | Source | Copy vault `.md` posts into `posts/` (config in `vault.local`, gitignored) |
| `publish-from-vault.sh` | Source | Sync posts from vault, then run publish.py |
| `vault.local.example` | Source | Template for per-machine vault path config |
| `vault.local` | Source (gitignored) | Local vault path config, per machine |
| `config.yml` | Source | Site title, domain, icon |
| `robots.txt` | Source | AI crawler opt-out, Content-Signal, and canary comment |
| `_config.yml` | Source | Jekyll excludes — prevents uncannied `/posts/*.html` duplicates |
| `css/main.css` | Source | Blog styling, dark mode, sidenote styles |
| `publish.py` (FOOTNOTE_JS) | Source | Inline JS for sidenote positioning & narrow-screen tooltip |
| `index.html` | Generated | Post listing / homepage |
| `feed.xml` | Generated | RSS feed |
| `*.html` (at root) | Generated | Per-category post listings (e.g. `general.html`) |

## Stylistic inspiration

- [vitalik.eth.limo](https://vitalik.eth.limo)
- [shaping.systems](https://shaping.systems)
- [turntrout.com](https://turntrout.com)
- [gwern.net](https://gwern.net)
- [lesswrong.com](https://lesswrong.com)

## Dev commands

```sh
# Build all posts locally (requires pandoc)
python3 publish.py

# Build + serve locally (http://localhost:8000)
./serve.sh
```

## Architecture notes

- **No build tool beyond pandoc.** No npm, no bundler. Pure Python + pandoc.
- **GitHub Pages** is configured to serve from the root of the main branch.
- **Generated files are committed to the repo** — this is intentional so GitHub Pages can serve them directly without an extra build step. Run `python3 publish.py` before every commit to regenerate them.
- Dark/light mode toggle is pure CSS/JS (no framework).
- Categories are derived from the `categories` field in each post's frontmatter.
- **Category sort order**: category pages default to date-descending. Set `category_sort: {category: alphabetical}` in `config.yml` to sort a category's posts alphabetically by title (case-insensitive) instead. Only `alphabetical` is supported; any other value falls back to date order.
- **Homepage category line**: set `home_categories: {pinned: [cat, ...], max: N}` in `config.yml` to cap the homepage header to N categories. `pinned` categories always show; the rest are picked client-side by `CATEGORY_RANDOMIZE_JS` on every visit (round-robin across posts so one topic's categories don't dominate, then shuffled into random order). `max` defaults to all categories; the feature is homepage-only (category/archive pages keep the full list).
- **Sidenote margin-footnotes**: `reorganize_footnotes()` in `publish.py` runs post-pandoc: extracts footnote content from the end-section via regex (handling both pandoc 2's `<section>` and pandoc 3's `<aside>` containers), wraps each footnote ref with `.sidenote-wrapper`/`.sidenote-content`, and replaces the end-section with a compact version. `FOOTNOTE_JS` positions sidenotes on load/resize and handles narrow-screen click-to-expand tooltips. On wide screens (≥1024px), sidenote width adapts via JS (`avail = innerWidth - content.rightEdge - 30px - 20px`, clamped 150–270px).
- **Short-post previews on TOC pages**: posts under `TOC_PREVIEW_MAX_WORDS` (150, constant in `publish.py`) get a native `<details>`/`<summary>` expander showing the full rendered post inline on the homepage, category pages, and date archives. The preview uses the raw pre-wrapper pandoc HTML (no code/math copy buttons, footnotes section stripped) so no dead JS helpers ship on index pages. The toggle is pure CSS; styles live under `/post-list` rules in `css/main.css`.
- **AI training canary / opt-out**: `BIGBENCH_CANARY`, `SITE_CANARY_GUID`, and `CANARY_TEXT` in `publish.py` are inserted into every generated page via the small collapsible `CANARY_FOOTER` (post pages, homepage, category pages, date archives) and into `PRE_HEADER` as `noai`/`noimageai` and TDM meta tags. `feed.xml` item descriptions and the channel `<copyright>` also carry the canary. `robots.txt` holds the canary, a `Content-Signal` line, and `Disallow` rules for training crawlers. `_config.yml` excludes `posts/` and non-site source files from Jekyll so no uncannied duplicate `/posts/*.html` pages are published. Do not remove the canary; run `python3 publish.py` after any change.

## Constraints

- Every post must have a `date` field in YAML frontmatter.
- `pandoc` must be installed to build locally or in CI.
- **URLs**: posts at `/slug.html`, categories at `/category.html` (e.g. `/hello-world.html`, `/general.html`).
- If a post slug collides with a category name, the category page gets `-group` appended (e.g. `general-group.html`).
- Generated `.html` files sit alongside source files in the repo root — don't manually modify them.
