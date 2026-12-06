# Local development

How to preview and debug this site on your machine. (`INSTALL.md`, `CUSTOMIZE.md` and the other root docs are al-folio's upstream docs.)

## One-time setup (macOS)

```bash
brew install rbenv imagemagick     # skip what you already have
rbenv install                      # installs the Ruby pinned in .ruby-version (3.3.x, same minor as CI)
gem install bundler
bundle install                     # gems go to vendor/bundle (see .bundle/config)
pip install -r requirements.txt    # optional: Jupyter notebook embeds + Scholar citation script
```

## Live preview

```bash
bin/dev                 # http://127.0.0.1:4000, live-reloads the browser on save
bin/dev --drafts        # also render _drafts/ (al-folio's feature demo posts live there)
bin/dev --fresh         # wipe _site/.jekyll-cache first (use when something looks stale)
bin/dev --production    # JEKYLL_ENV=production: minified HTML/JS, analytics tags, strict CSP
bin/dev --host 0.0.0.0  # preview from your phone on the same network
bin/dev -- --incremental  # pass extra flags through to `jekyll serve`
```

Jekyll doesn't re-read `_config.yml` by itself, so `bin/dev` restarts it when that file changes. If a build fails, `bin/dev` keeps watching `_config.yml` and retries when you save it. Errors appear in the terminal with full Ruby backtraces (`--trace`).

In VS Code, **Terminal → Run Build Task** (⇧⌘B) starts `bin/dev`. Other tasks are under **Terminal → Run Task**.

The first build is slow because ImageMagick generates the responsive image sizes. Later builds reuse them.

### Docker alternative

`docker compose up` serves at http://localhost:8080 using al-folio's prebuilt image, so you don't need Ruby locally. It's slower to live-reload on macOS.

## Content workflows

| Task                                   | Command                                                                                                                                               |
| -------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| Publish new Substack posts on the blog | `bin/refresh-rss`, then commit `substack.rss`                                                                                                         |
| Refresh Google Scholar citation badges | `python3 bin/update_scholar_citations.py`, then commit `_data/citations.yml` (the **Update Google Scholar Citations** workflow also runs Mon/Wed/Fri) |
| Reproduce the CI build                 | `JEKYLL_ENV=production bundle exec jekyll build && npx purgecss -c purgecss.config.js`                                                                |

Substack blocks feed requests from CI runners, so the blog reads posts from the committed `substack.rss` snapshot. This is set with `rss_file:` under `external_sources` in `_config.yml`.

## Syncing with upstream al-folio

The `upstream` remote points at https://github.com/alshedivat/al-folio. This site tracks the **v0.x** (Bootstrap/jQuery) line, last synced at upstream commit `196b029e` (2026-05-24, just before v1.0). Upstream v1.0+ is a ground-up rewrite into `al_*` plugin gems with a Tailwind runtime, so moving to it is a migration rather than a merge.

To pull in later upstream fixes, cherry-pick them selectively. For example: `git fetch upstream && git log upstream/main`, then `git cherry-pick -x <sha>`.
