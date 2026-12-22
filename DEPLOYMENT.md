# Deployment

The site is deployed with **GitHub Actions** (`.github/workflows/pages.yml`). This method was chosen over
"Deploy from a branch" for three reasons: it runs current Jekyll 4 instead of the older version GitHub's built-in builder uses,
it runs the content validator before every deployment, and it allows the small local plugin in `_plugins/`.

```text
push to main ──► validate content ──► build (published items only) ──► check links + draft leaks ──► deploy
```

If any step fails, nothing is deployed and the live site stays as it was.

## One-time setup

The values below are placeholders until the GitHub username is confirmed.

1. **Decide the address.**
   - User site: repository **`<username>.github.io`** → `https://<username>.github.io/` (recommended)
   - Project site: any repository name, e.g. `portfolio` → `https://<username>.github.io/portfolio/`. The workflow passes the right base path automatically.
2. **Create the repository** at <https://github.com/new>:
   - Name: `<username>.github.io`
   - Visibility: **Public**. Free GitHub Pages needs a public repository, and every committed file and its history will be visible.
   - Do **not** add a README, .gitignore or licence. The project already has its files.
3. **Set the site URL** in `_config.yml`: `url: "https://<username>.github.io"`
4. **Review what will be published.** Run `git status` after `git add .` and read the list. Drafts are included in the repository even though they don't appear on the website.
5. **Push** (first time only):

   ```powershell
   cd D:\Portfolio
   git init
   git add .
   git status
   git diff --cached --stat
   git commit -m "Initial personal portfolio"
   git branch -M main
   git remote add origin https://github.com/<username>/<username>.github.io.git
   git push -u origin main
   ```

   Git asks you to sign in through your browser (Git Credential Manager). Never paste a password or token into a file.
6. **Turn on Pages:** Repository → **Settings → Pages → Build and deployment → Source: GitHub Actions**.
7. **Run it:** go to the **Actions** tab. The "Build and deploy site" run starts automatically on push. You can also start it with **Run workflow**. When it is green, open the URL shown in the deploy step.

## Every update after that

```powershell
ruby scripts/validate.rb
bundle exec jekyll build ; ruby scripts/validate.rb --site
git add <changed files>
git commit -m "Describe the change"
git push
```

The site updates in about 1–3 minutes.

## Checking a deployment

- **Actions** tab: both `build` and `deploy` jobs are green.
- The live URL loads over `https://`, and the changed page shows the update. Use a hard refresh (`Ctrl+F5`), because the Pages CDN can cache for a few minutes.
- Spot-check the navigation, images and the search page.
- If you unpublished something, confirm its old URL now returns the 404 page.

## Troubleshooting (without breaking anything)

| Symptom | What to do |
| --- | --- |
| `Validate content` step fails | Open the step log. It lists the files and fields to fix (see CONTENT_GUIDE.md → Fixing validation errors). Fix, commit, push. |
| `Build site` fails | Read the Liquid/YAML error and the file named in it. Reproduce locally with `bundle exec jekyll build`. |
| `Check built site` fails with `broken internal link` | A link or image path is wrong. Remember that case matters on GitHub: `Photo.JPG` ≠ `photo.jpg`. |
| `deploy` fails with a permissions or environment error | Settings → Pages → Source must be **GitHub Actions**. Settings → Environments → `github-pages` must allow the `main` branch. |
| Site shows 404 right after the first deploy | Wait up to 10 minutes and hard-refresh. Check that the repository name is exactly `<username>.github.io`. |
| CSS missing on a project site | The workflow sets the base path itself. Make sure links in content use `/assets/…` paths (the templates apply `relative_url`). |
| `bundle install` fails in Actions after a gem update | Run `bundle lock --add-platform x86_64-linux` locally, then commit `Gemfile.lock`. |

To undo a bad change that is already live, use `git revert <commit>` then `git push`. Never force-push.

## Custom domain (optional, later)

Settings → Pages → Custom domain, then follow GitHub's DNS instructions. Set `url:` in `_config.yml` to the new domain.

Official docs:
- <https://docs.github.com/en/pages/quickstart>
- <https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site>
