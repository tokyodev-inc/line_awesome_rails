require "rails"
require "action_view"
require "inline_svg"
require "line_awesome_rails"
require_relative "../app/helpers/line_awesome_rails_helper"
require "minitest/autorun"

module RenderCounter
  class << self
    attr_accessor :count
  end
  self.count = 0

  def generate_html_from(...)
    RenderCounter.count += 1
    super
  end
end
InlineSvg::TransformPipeline.singleton_class.prepend RenderCounter
