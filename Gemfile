source "https://rubygems.org"

# Built by GitHub Actions (see .github/workflows/pages.yml), so the site can use
# current Jekyll 4 rather than the older version bundled with "Deploy from a branch".
gem "jekyll", "~> 4.4"

group :jekyll_plugins do
  gem "jekyll-feed", "~> 0.17"
  gem "jekyll-sitemap", "~> 1.4"
  gem "jekyll-seo-tag", "~> 2.8"
end

# Windows: timezone data and Ruby 3.x standard-library gems Jekyll relies on.
platforms :windows, :mingw, :x64_mingw, :mswin do
  gem "tzinfo", ">= 1", "< 3"
  gem "tzinfo-data"
end

gem "webrick", "~> 1.8"
gem "csv"
gem "base64"
gem "bigdecimal"
gem "logger"
