require "concurrent/map"

module LineAwesomeRailsHelper
  # Shared between requests, so each entry is frozen: a caller that mutates
  # one raises instead of changing the markup on every later page.
  CACHE = Concurrent::Map.new
  # Options can carry per-record values (a title, data attributes), so the
  # number of distinct keys has no natural bound.
  CACHE_LIMIT = 1_000

  def inline_line_awesome_svg(filename, transform_params)
    key = [filename, transform_params]
    CACHE.fetch(key) do
      svg = render_line_awesome_svg(filename, transform_params)
      CACHE[key.deep_dup] = svg.freeze if cacheable_line_awesome_svg?(filename, transform_params)
      svg
    end
  end

  private

  def render_line_awesome_svg(filename, transform_params)
    with_asset_finder(LineAwesomeRails::AssetFinder) do
      render_inline_svg(filename, transform_params)
    end
  end

  # inline_svg gives the <title> and <desc> a random id under aria, which must
  # stay unique on a page. Only shipped icons are kept, so a file name taken
  # from request input cannot fill the cache.
  def cacheable_line_awesome_svg?(filename, transform_params)
    !InlineSvg::TransformPipeline::Transformations.params_with_defaults(transform_params)[:aria] &&
      LineAwesomeRails::AssetFinder.bundled?(filename) &&
      CACHE.size < CACHE_LIMIT
  end
end
