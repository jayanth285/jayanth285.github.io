# Dirghasi Jayanth Kumar — personal website

A static personal portfolio built with [Jekyll](https://jekyllrb.com/) and hosted free on GitHub Pages.
All content lives in Markdown and YAML files. Add a file and the listing, detail page, home page,
search and sitemap update automatically. There is no database, server or paid service.

| You want to… | Read |
| --- | --- |
| Add or change content (blog, project, certificate, photo…) | [CONTENT_GUIDE.md](CONTENT_GUIDE.md) |
| Publish to GitHub Pages / fix a failed deployment | [DEPLOYMENT.md](DEPLOYMENT.md) |
| See what content exists, is draft, or is still missing | [CONTENT_INVENTORY.md](CONTENT_INVENTORY.md) |
| Instructions for future Claude Code sessions | [CLAUDE.md](CLAUDE.md) |

## Requirements (Windows)

| Tool | Version | Install |
| --- | --- | --- |
| Git | any recent | <https://git-scm.com/download/win> |
| Ruby + Devkit | 3.3 | <https://rubyinstaller.org/downloads/> — installed at `C:\Ruby33-x64` |
| Bundler | comes with Ruby | — |

Open a **new** PowerShell window after installing Ruby so `ruby` and `bundle` are on the PATH. Check with:

```powershell
ruby -v
bundle -v
```

## First-time setup

```powershell
cd D:\Portfolio
bundle config set --local path vendor/bundle   # keep gems inside the project
bundle install
```

## Everyday commands

| Command | What it does |
| --- | --- |
| `bundle exec jekyll serve` | Live preview of the **public** site at <http://127.0.0.1:4000/> (reloads when you save) |
| `bundle exec jekyll serve --unpublished --config _config.yml,_config_preview.yml` | Preview **including drafts**, marked “Draft”, with a yellow preview banner |
| `ruby scripts/new.rb` | Create a new draft entry from a template (asks questions) |
| `ruby scripts/validate.rb` | Check content files for mistakes |
| `bundle exec jekyll build` then `ruby scripts/validate.rb --site` | Build the public site into `_site/` and check it for broken links and draft leaks |

Press `Ctrl+C` to stop the preview server. Restart it after editing `_config.yml`.

## How the site is organised

```text
_config.yml            site settings, collections, defaults (everything starts unpublished)
_data/                 profile.yml (bio, highlights), skills.yml, social.yml (links), navigation.yml
_career/ _projects/ _apps/ _tools/ _certifications/ _sports/
_achievements/ _research/ _creative/ _gallery/ _posts/   ← content, one file per item
_templates/            copy-ready templates for every content type (never published)
_layouts/ _includes/   page designs — no need to touch for content changes
_plugins/dated.rb      tiny helper so undated items don't show a fake date
assets/css, assets/js  styles and small scripts
assets/images/…        photos, screenshots, logos      assets/documents/  resume PDF
scripts/               validate.rb (checker), new.rb (new-entry helper)
.github/workflows/     build → validate → deploy to GitHub Pages
*.html / *.md at root  the section pages (Home, About, Work, Projects, Blog …)
```

## Deployment, in short

Pushing to the `main` branch runs `.github/workflows/pages.yml`, which validates the content,
builds only **published** items, checks for draft leaks and broken links, and then deploys.
See [DEPLOYMENT.md](DEPLOYMENT.md) for one-time GitHub setup.

## Privacy note

A **public** repository shows every committed file and its full history, including drafts
(`published: false` hides an item from the website, **not** from the repository).
Keep anything private (unredacted certificates, ID documents, private notes) outside this folder,
or in `private/`, which is git-ignored.

## Known quirk (Windows only)

Because a folder called `D:\Resume` exists, Windows shows the built folder as `_site\Resume`.
URLs are unaffected (`/resume/` works locally and on GitHub, which builds on Linux).
