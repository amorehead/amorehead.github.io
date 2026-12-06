# Local development

How to preview and debug this site on your machine. al-folio's own documentation is in [`docs/`](docs/README.md).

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

The VS Code tasks and `bin/dev` also work on a fresh clone: `bin/dev` runs `bundle install` when gems are missing.

### Docker alternative

`docker compose up` serves at http://localhost:8080 using al-folio's prebuilt image, so you don't need Ruby locally. It's slower to live-reload on macOS.

## Content workflows

| Task                                   | Command                                                                                                                                               |
| -------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| Publish new Substack posts on the blog | `bin/refresh-rss`, then commit `substack.rss`                                                                                                         |
| Refresh Google Scholar citation badges | `python3 bin/update_scholar_citations.py`, then commit `_data/citations.yml` (the **Update Google Scholar Citations** workflow also runs Mon/Wed/Fri) |
| Reproduce the CI build                 | `JEKYLL_ENV=production bundle exec jekyll build && npx purgecss -c purgecss.config.js`                                                                |

Substack blocks feed requests from CI runners, so the blog reads posts from the committed `substack.rss` snapshot. This is set with `rss_file:` under `external_sources` in `_config.yml`.

## How the site is built (al-folio v1)

al-folio v1 is a thin starter: layouts, includes, styles and feature scripts come from versioned gems (`theme: al_folio_core` plus the `al_*` plugins), not from files in this repo. To find where a feature lives, see [`docs/BOUNDARIES.md`](docs/BOUNDARIES.md). Two rules from [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) explain most "I changed it and nothing happened" cases:

- A plugin must be listed in **both** the `Gemfile` (`group :al_folio_plugins`) and `plugins:` in `_config.yml`. If it's in only one, it's silently inactive.
- Features are gated by a site-wide flag and often by page front matter as well. When one is off, the feature renders nothing and gives no error.

To customize a gem-owned template for this site only, copy it to the same path here (for example `_layouts/bib.liquid`). Your copy overrides the gem's. Then run `bundle exec al-folio upgrade overrides audit` and commit `.al-folio-overrides.yml`, so future gem updates flag drift. To read a gem's files, run `bundle info --path al_folio_core`.

This site adds two small plugins of its own in `_plugins/`:

- `ext-posts-local-rss.rb` adds the `rss_file:` option to `al_ext_posts` (see above).
- `dev-csp-livereload.rb` relaxes the page's Content-Security-Policy in development builds only, so live reload can connect.

## Upgrading al-folio

The site is on al-folio **v1.2**. The `upstream` remote points at https://github.com/alshedivat/al-folio, and its release tags merge cleanly into this repo's history:

```bash
git fetch upstream --tags
git checkout -b upgrade-al-folio-vX.Y
git merge vX.Y                       # most changes are gem pins in Gemfile; content conflicts are rare
bundle install
bundle exec al-folio upgrade audit   # must report 0 blocking findings
bundle exec al-folio upgrade overrides audit
bin/dev                              # review home, publications, CV, blog, books, repositories
```

Read the release notes in `docs/releases/` first. The `Gemfile` pins exact gem versions, so `bundle update` alone won't upgrade anything. When merging, delete any demo content upstream adds, such as new sample posts and pages.
