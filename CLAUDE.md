# Instructions for Claude Code — portfolio site

This is the personal website of Dirghasi Jayanth Kumar: Jekyll 4, hosted on GitHub Pages and deployed by GitHub Actions.
Most requests will be **routine content updates**. Handle those by adding or editing content files only.
**Do not redesign, restructure or "improve" layouts, CSS or navigation during a content change** unless the user asks for it.

## Environment (Windows)

- Ruby 3.3 lives at `C:\Ruby33-x64\bin`. If `ruby` isn't found in a shell, prepend it first: `$env:Path = "C:\Ruby33-x64\bin;" + $env:Path`
- Gems are installed in `vendor/bundle` (`bundle config path vendor/bundle`). Always use `bundle exec jekyll …`.
- Shell: PowerShell 5.1 (no `&&`). Git Bash is also available.

## Commands

| Purpose | Command |
| --- | --- |
| Preview with drafts | `bundle exec jekyll serve --unpublished --config _config.yml,_config_preview.yml` → http://127.0.0.1:4000/ |
| Public build | `$env:JEKYLL_ENV='production'; bundle exec jekyll build` |
| Validate content | `ruby scripts/validate.rb` |
| Validate built site (links, draft leaks) | `ruby scripts/validate.rb --site` (after a public build, **not** a `--unpublished` one) |
| New draft from template | `ruby scripts/new.rb <type> "Title"` |

## Where content lives

| Request mentions… | Edit / create |
| --- | --- |
| blog, article, post | `_posts/YYYY-MM-DD-slug.md` (template `_templates/post.md`) |
| project, case study, lab | `_projects/slug.md` (`security: true` also lists it on Cybersecurity) |
| app, application, Kitna | `_apps/slug.md` |
| tool, script, utility | `_tools/slug.md` |
| certificate, certification | `_certifications/slug.md` (category `Security` → Cybersecurity page) |
| karate, boxing, sport | `_sports/slug.md` |
| award, ranking, milestone | `_achievements/slug.md` |
| job, role, experience | `_career/YYYY-org.md` |
| research, write-up | `_research/slug.md` (defensive and authorised only) |
| JD Arts, artwork, film | `_creative/slug.md` |
| photo, gallery | `_gallery/slug.md` + image in `assets/images/gallery/` |
| bio, headline, highlights, education, portrait, resume | `_data/profile.yml` |
| skills | `_data/skills.yml` |
| LinkedIn, GitHub, email, links | `_data/social.yml` |
| menu | `_data/navigation.yml` (only when asked) |

Images go under `assets/images/<area>/`, documents under `assets/documents/`. Use lowercase hyphenated file names.
Copy user-supplied files into the right folder; never hotlink or invent them.

## Workflow for every content request

1. Identify the collection and template (table above). Read an existing item of that type first.
2. Add or edit **only** that content file and its approved assets. Keep the existing entries, design and unrelated files as they are.
3. New items get `published: false` unless the user explicitly says to publish.
4. Separate planned work from completed work. Never invent dates, metrics, credential IDs, links, employers' details, testimonials or evidence. If a fact is missing, leave the field empty and ask.
5. Run `ruby scripts/validate.rb`, do a public build, run `ruby scripts/validate.rb --site`, and preview the page if possible.
6. Show the user a short summary: the files changed and what will become public.
7. Commit and push **only after the user approves** in this conversation. Use clear messages ("Add OSCP certificate").
8. After pushing, check that the Actions run succeeded and the live page shows the change.

## Safety rules

- The repository is public. Committed files and history are visible to anyone, drafts included. Never commit secrets, tokens, phone numbers, home addresses, ID documents, unredacted certificates (certificate or licence numbers), private employer or client material, or private notes. Suggest `private/` (git-ignored) or a location outside the repo.
- Use only links and handles the user supplied. Never guess a GitHub or LinkedIn URL.
- Security content must be defensive and about authorised systems: no live targets, working exploit chains, secrets or customer data.
- Never force-push, rewrite published history, delete the repository, or change repository or Pages settings without explicit approval.
- Don't add analytics, trackers, remote scripts, web fonts from CDNs, comment systems, contact-form back ends or logins unless asked.

## Architecture notes (for non-routine changes)

- All collections default to `published: false` in `_config.yml` → `defaults`. Jekyll then excludes them from the build, listings, `search.json`, the sitemap and the feed.
- `_config_preview.yml` sets `preview_mode: true` (yellow banner, unverified highlights shown). It is only ever used locally together with `--unpublished`.
- `_plugins/dated.rb` sets `has_date` so items without a `date` don't display the build date. Templates check `has_date`, not `date`.
- Listings use `_layouts/collection.html` (`list:` front matter). Detail pages use `_layouts/item.html`. Posts use `_layouts/post.html`.
- Collections with `output: false` (career, certifications, achievements, gallery) have no detail pages. They render inside their listing page.
- Display labels and empty-state text for each collection are in `_data/collections.yml`.
- Deployment: `.github/workflows/pages.yml` (validate → build → check → deploy). Pages Source must be set to "GitHub Actions".
- Windows quirk: `D:\Resume` exists, so the built folder shows as `_site\Resume`. This is harmless.
