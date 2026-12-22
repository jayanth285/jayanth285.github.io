# frozen_string_literal: true

# ---------------------------------------------------------------------------
# Content validator — runs locally and in the deployment workflow. No network.
#
#   ruby scripts/validate.rb            # check content files
#   ruby scripts/validate.rb --site     # also check the built site in _site/
#   ruby scripts/validate.rb --site DIR # check a different build folder
#
# Exit code 1 = errors found (deployment stops). Warnings never fail the run.
# ---------------------------------------------------------------------------

require "yaml"
require "date"
require "set"

ROOT = File.expand_path("..", __dir__)
Dir.chdir(ROOT)

STATUSES = %w[planned in-progress completed archived].freeze

# Fields a PUBLISHED item must fill in, per collection folder.
REQUIRED = {
  "_posts" => %w[title date description category],
  "_projects" => %w[title description category status],
  "_apps" => %w[title description platform],
  "_tools" => %w[title description purpose status],
  "_certifications" => %w[title],
  "_sports" => %w[title description discipline],
  "_achievements" => %w[title description],
  "_research" => %w[title date description scope],
  "_creative" => %w[title description medium],
  "_gallery" => %w[title image image_alt caption],
  "_career" => %w[role organization start],
}.freeze

# Collections that get their own page, and the URL prefix they use.
OUTPUT_PREFIX = {
  "_projects" => "projects", "_apps" => "applications", "_tools" => "tools",
  "_sports" => "sports", "_research" => "research", "_creative" => "creative",
}.freeze

IMAGE_FIELDS = %w[image].freeze
IMAGE_LIST_FIELDS = %w[screenshots photos gallery].freeze
URL_FIELDS = %w[repository_url live_url documentation_url verification_url store_url].freeze

@errors = []
@warnings = []

def err(file, msg) = @errors << "#{file}: #{msg}"
def warn_(file, msg) = @warnings << "#{file}: #{msg}"

def front_matter(path)
  text = File.read(path, encoding: "UTF-8")
  return nil unless text.start_with?("---")

  yaml = text.split(/^---\s*$/, 3)[1]
  YAML.safe_load(yaml.to_s, permitted_classes: [Date, Time], aliases: false) || {}
rescue Psych::SyntaxError => e
  err(path, "front matter is not valid YAML (#{e.message.lines.first.strip})")
  {}
end

def blank?(v) = v.nil? || (v.respond_to?(:empty?) && v.empty?) || v.to_s.strip.empty?

def local_asset_exists?(src)
  return true if src =~ %r{\Ahttps?://}

  File.file?(File.join(ROOT, src.sub(%r{\A/}, "")))
end

published_slugs = Hash.new { |h, k| h[k] = [] }
unpublished_urls = []

REQUIRED.each_key do |dir|
  next unless Dir.exist?(dir)

  slugs = {}
  Dir.glob("#{dir}/**/*.{md,markdown,html}").sort.each do |path|
    fm = front_matter(path)
    if fm.nil?
      err(path, "missing front matter (the file must start with ---)")
      next
    end

    base = File.basename(path, ".*")
    slug = dir == "_posts" ? base.sub(/\A\d{4}-\d{2}-\d{2}-/, "") : base
    published = fm["published"] == true

    # File name rules
    if base !~ /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/
      err(path, "file name should be lowercase words separated by hyphens (e.g. my-new-project.md)")
    end
    if dir == "_posts" && base !~ /\A\d{4}-\d{2}-\d{2}-/
      err(path, "blog file names must start with the date: YYYY-MM-DD-title.md")
    end
    if slugs[slug]
      err(path, "duplicate name '#{slug}' (also #{slugs[slug]}) — two items would share one URL")
    end
    slugs[slug] = path

    # Values that must be valid even on drafts
    if fm.key?("published") && ![true, false].include?(fm["published"])
      err(path, "published must be true or false (no quotes)")
    end
    if fm.key?("featured") && ![true, false, nil].include?(fm["featured"])
      err(path, "featured must be true or false (no quotes)")
    end
    if fm["status"] && !STATUSES.include?(fm["status"].to_s)
      err(path, "status '#{fm['status']}' is not one of: #{STATUSES.join(', ')}")
    end
    if fm.key?("date") && !blank?(fm["date"]) && !fm["date"].is_a?(Date) && !fm["date"].is_a?(Time)
      begin
        Date.parse(fm["date"].to_s)
      rescue ArgumentError
        err(path, "date '#{fm['date']}' is not a real date — use YYYY-MM-DD")
      end
    end
    if fm.key?("tags") && !fm["tags"].nil? && !fm["tags"].is_a?(Array)
      err(path, "tags must be a list, e.g. tags: [\"One\", \"Two\"]")
    end

    unless published
      if (prefix = OUTPUT_PREFIX[dir])
        unpublished_urls << "/#{prefix}/#{slug}/"
      elsif dir == "_posts"
        unpublished_urls << "/#{slug}/" # matched against the end of blog URLs
      end
      next
    end

    published_slugs[dir] << slug

    # Published items: required fields
    REQUIRED[dir].each do |field|
      next if dir == "_certifications" && field == "date"

      err(path, "published item is missing '#{field}'") if blank?(fm[field])
    end
    if %w[_certifications _achievements].include?(dir) && blank?(fm["date"]) && blank?(fm["year"])
      warn_(path, "no date — add `date: YYYY-MM-DD` (or `year:`) when you know it")
    end
    if dir == "_certifications" && blank?(fm["issuer"])
      warn_(path, "no issuer — add the issuing organisation if you know it")
    end
    if dir == "_achievements" && blank?(fm["verification_url"])
      warn_(path, "no verification_url (proof link) — add one if a public proof exists")
    end

    # Images
    IMAGE_FIELDS.each do |f|
      next if blank?(fm[f])

      err(path, "#{f} file not found: #{fm[f]}") unless local_asset_exists?(fm[f].to_s)
      warn_(path, "#{f} has no image_alt (describe the image for screen readers)") if blank?(fm["image_alt"]) && dir != "_gallery"
    end
    IMAGE_LIST_FIELDS.each do |f|
      Array(fm[f]).each do |img|
        src = img.is_a?(Hash) ? img["src"] : img
        next if blank?(src)

        err(path, "#{f} image not found: #{src}") unless local_asset_exists?(src.to_s)
        warn_(path, "#{f} image #{src} has no alt text") if img.is_a?(Hash) && blank?(img["alt"])
      end
    end

    # Links
    URL_FIELDS.each do |f|
      v = fm[f]
      next if blank?(v)

      err(path, "#{f} must start with https:// (got '#{v}')") unless v.to_s =~ %r{\Ahttps?://}
    end

    # Honesty check: completed projects should show some evidence
    if fm["status"] == "completed" && blank?(fm["outcomes"]) && blank?(fm["evidence"]) && blank?(fm["repository_url"])
      warn_(path, "marked completed but has no outcomes, evidence or repository_url")
    end
  end
end

# Profile data
profile = YAML.safe_load(File.read("_data/profile.yml", encoding: "UTF-8"), permitted_classes: [Date]) rescue nil
if profile.nil?
  err("_data/profile.yml", "could not be read as YAML")
else
  %w[portrait resume].each do |f|
    next if blank?(profile[f])

    err("_data/profile.yml", "#{f} file not found: #{profile[f]}") unless local_asset_exists?(profile[f].to_s)
  end
end
social = YAML.safe_load(File.read("_data/social.yml", encoding: "UTF-8")) rescue nil
Array(social).each do |l|
  next if blank?(l["url"])

  unless l["url"].to_s =~ %r{\A(https://|mailto:)}
    err("_data/social.yml", "#{l['name']} url must start with https:// or mailto:")
  end
end

# ---------------------------------------------------------------------------
# Built-site checks
# ---------------------------------------------------------------------------
if (i = ARGV.index("--site"))
  site_dir = ARGV[i + 1] && !ARGV[i + 1].start_with?("--") ? ARGV[i + 1] : "_site"
  site_dir = File.expand_path(site_dir, ROOT)
  if !Dir.exist?(site_dir)
    err(site_dir, "build folder not found — run `bundle exec jekyll build` first")
  else
    cfg = YAML.safe_load(File.read("_config.yml", encoding: "UTF-8"), permitted_classes: [Date]) || {}
    baseurl = (ENV["SITE_BASEURL"] || cfg["baseurl"]).to_s.chomp("/")

    # 1. Drafts must not leak into the public build.
    if File.exist?(File.join(site_dir, "index.html")) && File.read(File.join(site_dir, "index.html")).include?("preview-banner")
      warn_(site_dir, "this is a PREVIEW build (drafts included) — draft-leak checks skipped")
    else
      texts = {}
      %w[search.json sitemap.xml feed.xml].each do |f|
        p = File.join(site_dir, f)
        texts[f] = File.read(p, encoding: "UTF-8") if File.exist?(p)
      end
      html_files = Dir.glob(File.join(site_dir, "**/*.html"))
      all_html = html_files.map { |f| File.read(f, encoding: "UTF-8") }.join("\n")
      unpublished_urls.each do |u|
        if u.count("/") > 2 # collection item
          if File.exist?(File.join(site_dir, u, "index.html"))
            err(site_dir, "DRAFT LEAK: unpublished page was built at #{u}")
          end
          texts.each { |name, t| err(site_dir, "DRAFT LEAK: #{u} appears in #{name}") if t.include?("#{baseurl}#{u}") }
          err(site_dir, "DRAFT LEAK: a page links to unpublished #{u}") if all_html.include?("href=\"#{baseurl}#{u}\"")
        else # blog post slug
          leaked = Dir.glob(File.join(site_dir, "blog", "**", u.delete("/"), "index.html"))
          err(site_dir, "DRAFT LEAK: unpublished post built at #{leaked.first}") unless leaked.empty?
        end
      end
      if all_html.include?("badge-draft")
        err(site_dir, "DRAFT LEAK: a page shows a 'Draft' badge in the public build")
      end
    end

    # 2. Internal links and assets must resolve.
    broken = Set.new
    Dir.glob(File.join(site_dir, "**/*.html")).each do |file|
      html = File.read(file, encoding: "UTF-8")
      html.scan(/(?:href|src)="([^"#?]+)[^"]*"/).flatten.each do |link|
        next if link =~ %r{\A(https?:|mailto:|tel:|data:|//|javascript:)}
        next if link.strip.empty?

        path = if link.start_with?("/")
                 l = link.sub(/\A#{Regexp.escape(baseurl)}/, "")
                 File.join(site_dir, l)
               else
                 File.join(File.dirname(file), link)
               end
        path = File.join(path, "index.html") if link.end_with?("/") || File.directory?(path)
        next if File.exist?(path)

        broken << "#{file.sub(site_dir, '')} → #{link}"
      end
    end
    broken.each { |b| err("_site", "broken internal link #{b}") }
  end
end

# ---------------------------------------------------------------------------
puts
@warnings.each { |w| puts "  warning  #{w}" }
@errors.each { |e| puts "  ERROR    #{e}" }
counts = published_slugs.map { |d, s| "#{d.delete('_')}: #{s.size}" }.join(", ")
puts
puts "Published items — #{counts.empty? ? 'none yet' : counts}"
puts "Draft pages kept private: #{unpublished_urls.size}"
if @errors.empty?
  puts "OK — no errors#{@warnings.empty? ? '' : " (#{@warnings.size} warning#{'s' if @warnings.size != 1})"}."
else
  puts "#{@errors.size} error#{'s' if @errors.size != 1} found. Fix them and run again (see CONTENT_GUIDE.md → Fixing validation errors)."
  exit 1
end
