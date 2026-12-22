# frozen_string_literal: true

# Jekyll gives every collection item a `date`, falling back to the build time
# when the file has none. That would show a misleading "December 2026" on an
# undated certificate or achievement. This hook sets `has_date` on every item
# so templates only display dates that were really written in the file.
Jekyll::Hooks.register :site, :post_read do |site|
  site.documents.each do |doc|
    d = doc.data["date"]
    doc.data["has_date"] = !d.nil? && !d.equal?(site.time) && d != site.time
  end
end
