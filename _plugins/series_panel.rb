# frozen_string_literal: true

# The article layout can only add the series panel inside the theme's
# e-content. Move it just before, so IndieWeb readers and Bridgy Fed do not
# take the panel as the start of the article.
Jekyll::Hooks.register :documents, :post_render do |document|
  next unless document.data["series"]

  document.output = document.output.sub(
    %r{(<div class="e-content">\s*)(<!-- chulapa-search-skip -->.*?<!-- /chulapa-search-skip -->)}m
  ) { "#{Regexp.last_match(2)}\n            #{Regexp.last_match(1)}" }
end
