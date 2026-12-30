# frozen_string_literal: true

require_relative "lacold/version"
require_relative "lacold/color"
require_relative "lacold/catalog"
require_relative "lacold/theme"
require_relative "lacold/palettes"
require_relative "lacold/binary_plist"
require_relative "lacold/adapters"
require_relative "lacold/artifacts"
require_relative "lacold/builder"
require_relative "lacold/site_builder"
require_relative "lacold/validator"
require_relative "lacold/cli"

module Lacold
  class Error < StandardError; end

  class << self
    def themes(colors: nil, modes: nil, **options)
      options[:color] = Array(colors).join(",") if colors
      options[:mode] = Array(modes).join(",") if modes
      Request.new(options.transform_keys(&:to_s)).themes
    end

    def backgrounds = Catalog::BACKGROUNDS
    def colors = Catalog::LEGACY
    def modes = Catalog::MODES
  end
end
