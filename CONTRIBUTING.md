# Contributing

This is a personal site with one owner. To change content, follow [CONTENT_GUIDE.md](CONTENT_GUIDE.md).

Before every commit:

1. `ruby scripts/validate.rb`, then `bundle exec jekyll build` and `ruby scripts/validate.rb --site`, with no errors.
2. Check `git status`: only the files you meant to change, and nothing private (see the privacy note in README.md).
3. Write a short, descriptive commit message ("Add Kitna screenshots").

Layout, style or structure changes belong in their own commit, separate from content updates.
