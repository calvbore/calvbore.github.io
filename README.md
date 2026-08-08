# cqb-blog

Personal blog at [cqb.github.io](https://cqb.github.io) — a static site built with Python + pandoc, served via GitHub Pages.

## Quick start

```sh
# Install dependencies
sudo apt install pandoc
pip3 install pyyaml

# Build the site
python3 publish.py

# Serve locally
python3 -m http.server 8000
# → http://localhost:8000
```

## Adding a post

1. Write a markdown file with YAML frontmatter:

```yaml
---
title: My Post Title
date: YYYY-MM-DD
categories: [category1, category2]
---
```

2. Place it in `posts/<slug>.md`.
3. Run `python3 publish.py` to regenerate all HTML, then commit and push to `main`.

## Syncing from your Obsidian vault

Posts can be copied straight from a folder in your Obsidian vault. This is a
per-machine setup: `vault.local` holds the path to your vault and is
**gitignored**, so every clone points at its own vault without ever committing
the path to git history.

First-time setup on each machine:

```sh
cp vault.local.example vault.local
# edit vault.local and set VAULT_SOURCE to your blog folder inside the vault
```

Path format depends on the OS:

| Environment | Example |
|---|---|
| WSL | `/mnt/c/Users/you/Obsidian-vault/blog` |
| macOS / Linux | `/home/you/Obsidian-vault/blog` |
| git-bash | `C:/Users/you/Obsidian-vault/blog` |

Then either:

```sh
./sync_posts.sh           # copy vault posts into posts/ for review (no build)
./publish-from-vault.sh    # sync, then run python3 publish.py
```

`sync_posts.sh` copies every `.md` file in `VAULT_SOURCE` into `posts/`,
overwriting same-named files; it never deletes. Review the synced files, run
the build, then commit and push as usual.

## Project structure

| Path | Description |
|---|---|
| `posts/` | Markdown source files |
| `publish.py` | Build script — parses frontmatter, runs pandoc, outputs HTML |
| `sync_posts.sh` | Copy vault `.md` posts into `posts/` |
| `publish-from-vault.sh` | Sync posts from vault, then run `publish.py` |
| `vault.local.example` | Template for per-machine vault path config |
| `vault.local` | Local (gitignored) vault path config |
| `config.yml` | Site title, domain, icon |
| `css/main.css` | Styling, dark mode, sidenotes |
| `*.html` (root) | Generated output (index, posts, categories) |
| `feed.xml` | Generated RSS feed |

## Tech

- **Python 3** — frontmatter parsing, HTML generation
- **pandoc** — markdown → HTML conversion
- **GitHub Pages** — hosting from the `main` branch root

Generated files are committed to the repo so GitHub Pages can serve them directly without a build step. Do **not** edit generated `.html` files by hand — they are overwritten on every build.
