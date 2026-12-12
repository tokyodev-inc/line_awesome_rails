require_relative "test_helper"

class LineAwesomeRailsHelperTest < Minitest::Test
  def setup
    LineAwesomeRailsHelper::CACHE.clear
    RenderCounter.count = 0
    @view = ActionView::Base.with_empty_template_cache.empty
    @view.extend InlineSvg::ActionView::Helpers, LineAwesomeRailsHelper
  end

  def test_returns_the_markup_inline_svg_renders
    uncached = @view.send(:with_asset_finder, LineAwesomeRails::AssetFinder) do
      @view.send(:render_inline_svg, "camera-solid.svg", { width: "1em", class: "fill-inherit" })
    end

    assert_match(/\A<svg /, uncached)
    assert_equal uncached, @view.inline_line_awesome_svg("camera-solid.svg", width: "1em", class: "fill-inherit")
    assert_equal uncached, @view.inline_line_awesome_svg("camera-solid.svg", width: "1em", class: "fill-inherit")
  end

  def test_renders_each_icon_and_options_once
    first = @view.inline_line_awesome_svg("camera-solid.svg", width: "1em")
    second = @view.inline_line_awesome_svg("camera-solid.svg", width: "1em")
    @view.inline_line_awesome_svg("camera-solid.svg", width: "2em")

    assert_same first, second
    assert_equal 2, RenderCounter.count
  end

  def test_aria_is_rendered_on_every_call
    first = @view.inline_line_awesome_svg("camera-solid.svg", title: "Camera", aria: true)
    second = @view.inline_line_awesome_svg("camera-solid.svg", title: "Camera", aria: true)

    assert_match(/aria-labelledby="a\w+"/, first)
    refute_equal first, second
    assert_empty LineAwesomeRailsHelper::CACHE.keys
  end

  def test_aria_enabled_by_a_configured_default_is_rendered_on_every_call
    InlineSvg.configure do |config|
      config.add_custom_transformation(
        attribute: :aria, transform: InlineSvg::TransformPipeline::Transformations::AriaAttributes, default_value: true
      )
    end

    refute_equal @view.inline_line_awesome_svg("camera-solid.svg", title: "Camera"),
      @view.inline_line_awesome_svg("camera-solid.svg", title: "Camera")
  ensure
    InlineSvg.reset_configuration!
  end

  def test_stops_adding_entries_at_the_limit
    LineAwesomeRailsHelper::CACHE_LIMIT.times { LineAwesomeRailsHelper::CACHE[it] = "" }

    @view.inline_line_awesome_svg("camera-solid.svg", width: "1em")

    assert_equal LineAwesomeRailsHelper::CACHE_LIMIT, LineAwesomeRailsHelper::CACHE.size
  end

  def test_options_mutated_after_the_call_do_not_change_the_cache_key
    options = { class: "fill-inherit" }
    cached = @view.inline_line_awesome_svg("camera-solid.svg", options)
    options[:class] = "fill-current"

    assert_same cached, @view.inline_line_awesome_svg("camera-solid.svg", { class: "fill-inherit" })
    assert_includes @view.inline_line_awesome_svg("camera-solid.svg", options), "fill-current"
  end

  def test_cached_markup_composes_in_views_and_refuses_mutation
    svg = @view.inline_line_awesome_svg("camera-solid.svg", width: "1em")

    assert_predicate svg, :frozen?
    assert_predicate svg + "Photos", :html_safe?
    assert_equal "#{svg}Photos", (svg + "Photos").to_s
    assert_equal "<span>#{svg}</span>", @view.content_tag(:span) { svg }
    assert_equal "#{svg}&lt;b&gt;", @view.safe_join([svg, "<b>"])
    assert_equal "<p>#{svg}</p>", @view.render(inline: "<p><%= svg %></p>", locals: { svg: })
    assert_raises(FrozenError) { svg << "x" }
  end

  def test_missing_file_placeholder_is_not_cached
    placeholder = @view.inline_line_awesome_svg("missing.svg", {})

    assert_includes placeholder, "SVG file not found: 'missing.svg'"
    assert_empty LineAwesomeRailsHelper::CACHE.keys
  end
end
