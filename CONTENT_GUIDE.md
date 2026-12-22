# Content guide

Everything on the site comes from plain text files. You never need to edit HTML or CSS to add content.

**The golden rules**

1. **One file per item.** A project is one `.md` file in `_projects/`, a blog post is one file in `_posts/`, and so on.
2. **Everything starts as a draft.** An item appears on the live site only when its file says `published: true`.
3. **Preview, check, then push.** Preview locally, run the validator, then commit and push (step 8).

---

## Where things go

| Content | Folder | Template | Web address | Shown on |
| --- | --- | --- | --- | --- |
| Blog post | `_posts/YYYY-MM-DD-title.md` | `_templates/post.md` | `/blog/YYYY/MM/title/` | Blog, home (latest 3), search, RSS |
| Project | `_projects/name.md` | `_templates/project.md` | `/projects/name/` | Projects, home if `featured`, Cybersecurity if `security: true` |
| Application | `_apps/name.md` | `_templates/app.md` | `/applications/name/` | Applications, home if `featured` |
| Tool | `_tools/name.md` | `_templates/tool.md` | `/tools/name/` | Tools, home if `featured` |
| Certification | `_certifications/name.md` | `_templates/certification.md` | — | Certifications, Achievements, Cybersecurity if category is `Security` |
| Sports | `_sports/name.md` | `_templates/sports.md` | `/sports/name/` | Sports |
| Achievement | `_achievements/name.md` | `_templates/achievement.md` | — | Achievements, Cybersecurity if category is `Security` |
| Career role | `_career/YYYY-org.md` | `_templates/career.md` | — | Career timeline (newest first) |
| Research note | `_research/name.md` | `_templates/research.md` | `/research/name/` | Research, Cybersecurity |
| Creative work | `_creative/name.md` | `_templates/creative.md` | `/creative/name/` | Creative studio |
| Gallery photo | `_gallery/name.md` | `_templates/gallery.md` | — | Gallery |
| Bio, highlights, education | `_data/profile.yml` | — | — | Home, About |
| Skills | `_data/skills.yml` | — | — | About, Cybersecurity |
| Public links | `_data/social.yml` | — | — | Contact, footer |

**File names:** lowercase words joined by hyphens (`secure-aws-architecture.md`). The file name becomes the web address, so avoid renaming a file once it is published.

## Shared fields

| Field | Meaning |
| --- | --- |
| `title` | Name shown on cards and pages |
| `description` | One sentence for cards, search and link previews |
| `date` / `updated` | `YYYY-MM-DD`. Delete the line if you don't know it, rather than guessing |
| `category` | One category. Listing filters are built from these |
| `tags` | List: `tags: ["Python", "AWS"]` |
| `image` / `image_alt` | Cover image path (`/assets/images/...`) and a description of it for screen readers |
| `featured` | `true` = also show on the home page |
| `published` | `true` = public. Anything else = draft |
| `status` | `planned`, `in-progress`, `completed` (only when truly finished) or `archived` |
| `repository_url`, `live_url`, `documentation_url`, `verification_url` | Optional `https://` links. A button appears only when a link is filled in |
| `order` | Optional number. Lower numbers are listed first |

Write the body under the second `---` in normal Markdown: `## Heading`, `- bullet`, `**bold**`, `[link](https://…)`, `![alt text](/assets/images/…)`.

---

## 1. Add a blog post

1. Create the file. Either run `ruby scripts/new.rb post "Understanding SAST, DAST and SCA"`, or copy `_templates/post.md` to `_posts/2026-12-22-understanding-sast-dast-sca.md`.
2. Fill in the front matter:

   ```yaml
   ---
   title: "Understanding SAST, DAST and SCA"
   description: "A practical introduction to complementary security testing techniques."
   date: 2026-12-22
   category: "Application Security"
   tags: ["SAST", "DAST", "SCA"]
   published: false
   ---
   ```

3. Write the article below the front matter.
4. Preview it with drafts (step 8). When you are happy, change it to `published: true`.

The date in the file name and in `date:` should match. A post dated in the future stays hidden until that date has passed **and** the site is rebuilt (by any push, or by re-running the workflow).

## 2. Add an application or a project

```powershell
ruby scripts/new.rb project "Secure AWS landing zone"
```

or copy `_templates/project.md` to `_projects/secure-aws-landing-zone.md`. Example:

```yaml
---
title: "EERP Enterprise DevSecOps"
description: "Independent lab for secure software delivery."
category: "DevSecOps"
tags: ["Laravel", "CI/CD", "Application Security"]
status: "in-progress"
security: true
technologies: ["Jenkins", "Laravel", "MySQL", "SonarQube", "Semgrep"]
image: "/assets/images/projects/eerp-devsecops/pipeline.png"
image_alt: "Diagram of the CI/CD pipeline with security scanning stages"
repository_url: "https://github.com/your-username/eerp-devsecops"
featured: true
published: true
---
```

For an **app**, use `_templates/app.md` in `_apps/`. List `features:` one per line, and set `store_url:` to its Play Store link.

## 3. Add a tool with a repository link and screenshots

1. Put the screenshots in `assets/images/projects/<tool-name>/` (or any folder under `assets/images/`).
2. Copy `_templates/tool.md` to `_tools/<tool-name>.md` and fill it in:

   ```yaml
   repository_url: "https://github.com/your-username/vulntrack"
   version: "1.0.0"
   license: "MIT"
   screenshots:
     - { src: "/assets/images/projects/vulntrack/dashboard.png", alt: "VulnTrack dashboard listing open findings", caption: "Dashboard" }
   ```

## 4. Add a certificate or sports achievement with a photo

**Certificate:** save a **redacted** image (hide certificate, licence and ID numbers) as `assets/images/certificates/oscp.jpg`, then edit `_certifications/oscp.md`:

```yaml
date: 2024-06-15
verification_url: "https://…"        # public verification page, if the issuer offers one
image: "/assets/images/certificates/oscp.jpg"
image_alt: "OSCP certificate"
published: true
```

**Sports:** save photos in `assets/images/sports/`, copy `_templates/sports.md` to `_sports/2025-state-championship.md`, and add the photos:

```yaml
photos:
  - { src: "/assets/images/sports/2025-final.jpg", alt: "Kumite final at the 2025 state championship", caption: "Final, 2025" }
```

For one-off milestones (a ranking, an award), use `_templates/achievement.md` in `_achievements/`.

## 5. Update your biography, skills and career

- **Bio, intro, portrait, highlights, education, interests:** edit `_data/profile.yml`. A home-page highlight shows on the live site only when it has `verified: true`.
- **Skills:** edit `_data/skills.yml`. These are plain lists, with no ratings.
- **Career:** edit the files in `_career/` (one per role). Add `responsibilities:` and `achievements:` as lists. Include only verified, non-confidential points, and no client names or internal figures.

## 6. Replace your resume and profile image safely

1. Save the files with the **same names** each time, so links never break:
   - `assets/documents/resume.pdf`
   - `assets/images/profile/portrait.jpg` (about 800×1000 px, under 300 KB)
2. The first time, set them in `_data/profile.yml`:

   ```yaml
   portrait: "/assets/images/profile/portrait.jpg"
   resume: "/assets/documents/resume.pdf"
   resume_updated: "2026-12-22"
   ```

3. Before adding a resume, remove your phone number and home address from it. A public PDF can be downloaded by anyone, forever.

The Resume page shows its download button only when the file actually exists.

## 7. Draft, publish, feature and reorder

| To… | Set in the file |
| --- | --- |
| Keep as a draft | `published: false` (the default) |
| Publish | `published: true` |
| Show on the home page | `featured: true` (projects, apps, tools, research, creative, sports) |
| Move up a list | `order: 1` (lower comes first; items without `order` follow, A–Z) |
| Unpublish later | `published: false` (the page disappears from the site on the next deploy) |

## 8. Preview, validate and push

```powershell
cd D:\Portfolio
bundle exec jekyll serve --unpublished --config _config.yml,_config_preview.yml   # drafts visible
# open http://127.0.0.1:4000/ and check your change; Ctrl+C to stop

ruby scripts/validate.rb                      # check content
bundle exec jekyll build                      # build the public version
ruby scripts/validate.rb --site               # check links and that no drafts leaked

git status                                    # review exactly what changed
git add _projects/my-new-project.md assets/images/projects/my-new-project/
git commit -m "Add My New Project"
git push
```

Within a few minutes the change is live. You can watch progress in the repository's **Actions** tab.

### Fixing validation errors

| Message | Fix |
| --- | --- |
| `missing 'description'` (or another field) | Fill in that field in the file's front matter |
| `status 'done' is not one of…` | Use `planned`, `in-progress`, `completed` or `archived` |
| `image file not found` | Check that the path starts with `/assets/` and the file name matches exactly (case matters on GitHub) |
| `must start with https://` | Paste the full link, including `https://` |
| `date … is not a real date` | Use `YYYY-MM-DD`, or delete the line |
| `front matter is not valid YAML` | Usually a missing quote, or a `:` inside an unquoted value. Put the value in `"double quotes"` |
| `duplicate name` | Two files have the same name. Rename one |
| `DRAFT LEAK` | Build with plain `bundle exec jekyll build` (no `--unpublished`) and check again |
| `broken internal link` | Fix the link or add the missing file |

## 9. Undo an accidental change with Git

```powershell
git status                          # see what changed
git restore _projects/kitna.md      # throw away unsaved edits to one file (not yet committed)
git log --oneline -10               # find a commit
git revert <commit-id>              # undo a commit that was already pushed (safe, keeps history)
git push
```

Avoid `git reset --hard` and `git push --force`. They can permanently delete work.

## 10. Change the navigation or add a section (rarely needed)

- **Rename or reorder the menu:** edit `_data/navigation.yml`.
- **New section with its own items** (for example "Talks"):
  1. In `_config.yml` under `collections:`, add `talks: { output: true, permalink: /talks/:name/ }`, and add a matching entry under `defaults:` with `published: false`.
  2. Add `talks:` to `_data/collections.yml` (title, singular, url, empty message).
  3. Create `talks.md` with `layout: collection` and `list: talks`.
  4. Add it to `_data/navigation.yml`, and add the folder to `REQUIRED` in `scripts/validate.rb`.
  5. Restart the preview server.

---

## Asking Claude Code to make the change

You can paste a request like this into Claude Code:

> Add a **[content type]** with **[title, details, date, image file, links, status, visibility: draft/published]**. Use the existing collection and layout; do not change site architecture.

For example:

> Add a **certification**: "AWS Certified Security – Specialty", issuer Amazon Web Services, date 2026-11-30, verification link https://…, image `D:\Downloads\aws-cert-redacted.png`. Publish it.

Claude Code follows the rules in `CLAUDE.md`: it adds only the relevant file and asset, validates, previews, and asks before pushing.
