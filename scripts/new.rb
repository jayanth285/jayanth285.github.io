# frozen_string_literal: true

# ---------------------------------------------------------------------------
# Create a new DRAFT content file from a template. Local only: it never
# publishes, commits or pushes anything.
#
#   ruby scripts/new.rb                          # asks you questions
#   ruby scripts/new.rb project "My new project" # quick form
#   ruby scripts/new.rb post "Understanding SAST, DAST and SCA"
#
# Types: post project app tool certification sports achievement career
#        research creative gallery
# ---------------------------------------------------------------------------

require "date"

ROOT = File.expand_path("..", __dir__)

TYPES = {
  "post" => "_posts", "project" => "_projects", "app" => "_apps", "tool" => "_tools",
  "certification" => "_certifications", "sports" => "_sports", "achievement" => "_achievements",
  "career" => "_career", "research" => "_research", "creative" => "_creative", "gallery" => "_gallery",
}.freeze

def ask(prompt, default = nil)
  print default ? "#{prompt} [#{default}]: " : "#{prompt}: "
  answer = $stdin.gets.to_s.strip
  answer.empty? ? default.to_s : answer
end

def slugify(text)
  text.downcase.unicode_normalize(:nfkd).gsub(/[^\x00-\x7F]/, "")
      .gsub(/[^a-z0-9]+/, "-").gsub(/\A-+|-+\z/, "")[0, 60].sub(/-+\z/, "")
end

# Quote a value safely for YAML front matter.
def yq(value) = "\"#{value.to_s.gsub('\\', '\\\\\\\\').gsub('"', '\\"').gsub(/[\r\n]+/, ' ')}\""

type = ARGV[0] || ask("Type (#{TYPES.keys.join(', ')})", "post")
abort "Unknown type '#{type}'. Choose one of: #{TYPES.keys.join(', ')}" unless TYPES.key?(type)

title = ARGV[1] || ask("Title")
abort "A title is required." if title.strip.empty?

interactive = ARGV.length < 2
description = interactive ? ask("One-sentence description", "") : ""
category = interactive ? ask("Category", "") : ""
date = interactive ? ask("Date (YYYY-MM-DD)", Date.today.iso8601) : Date.today.iso8601
begin
  Date.iso8601(date)
rescue ArgumentError
  abort "Date must look like YYYY-MM-DD."
end
image = interactive ? ask("Image path, e.g. /assets/images/projects/x.png (optional)", "") : ""
if !image.empty?
  abort "Image path must start with /assets/ (no ../ allowed)." unless image.start_with?("/assets/") && !image.include?("..")
  warn "Note: #{image} does not exist yet — add the file before publishing." unless File.file?(File.join(ROOT, image))
end

slug = slugify(title)
abort "Could not make a file name from that title — use letters or numbers." if slug.empty?

dir = File.join(ROOT, TYPES[type])
name = type == "post" ? "#{date}-#{slug}.md" : "#{slug}.md"
path = File.join(dir, name)
abort "#{TYPES[type]}/#{name} already exists — choose a different title or edit that file." if File.exist?(path)

template = File.read(File.join(ROOT, "_templates", "#{type}.md"), encoding: "UTF-8")
# Drop the "Copy to …" instruction comments at the top of the template.
template = template.sub(/\A---\n(?:#[^\n]*\n)+/, "---\n")

fill = lambda do |text, key, value|
  text.sub(/^#{key}:.*$/) { "#{key}: #{value}" }
end
out = fill.call(template, "title", yq(title))
out = fill.call(out, "description", yq(description)) if out =~ /^description:/
out = fill.call(out, "category", yq(category)) if !category.empty? && out =~ /^category:/
out = fill.call(out, "date", date) if out =~ /^date:/
out = fill.call(out, "image", yq(image)) if !image.empty? && out =~ /^image:/
out = fill.call(out, "published", "false")

Dir.mkdir(dir) unless Dir.exist?(dir)
File.write(path, out, mode: "wx", encoding: "UTF-8")

puts
puts "Created draft: #{TYPES[type]}/#{name}"
puts "Next:"
puts "  1. Fill in the file (it is a draft: published: false)."
puts "  2. Preview drafts:  bundle exec jekyll serve --unpublished --config _config.yml,_config_preview.yml"
puts "  3. When it is ready, set published: true and run:  ruby scripts/validate.rb"
