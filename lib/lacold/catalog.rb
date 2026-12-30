# frozen_string_literal: true

require "json"

module Lacold
  module Catalog
    PRESETS = {
      "pure" => %w[air none pure],
      "air" => %w[air blue ink],
      "paper" => %w[paper pink ink],
      "sage" => %w[sage green ink],
      "rainbow" => %w[paper blue rainbow]
    }.each_value(&:freeze).freeze
    BACKGROUNDS = %w[air paper sage].freeze
    ACCENTS = %w[none blue green orange pink purple].freeze
    SYNTAX = %w[pure ink rainbow].freeze
    LEGACY = (ACCENTS.drop(1) + ["rainbow"]).freeze
    MODES = %i[light dark].freeze
    ALL = BACKGROUNDS.product(ACCENTS, SYNTAX).each(&:freeze).freeze
    DIMENSIONS = %w[background accent syntax].freeze

    module_function

    def family(tuple)
      PRESETS.key(tuple) || tuple.join("-")
    end

    def legacy(color)
      validate(color, LEGACY, "color")
      color == "rainbow" ? %w[air blue rainbow] : ["air", color, "ink"]
    end

    def validate(value, available, key)
      return value if available.include?(value)

      raise Error, "unknown #{key}: #{value.inspect} (available: #{available.join(', ')})"
    end

    def describe
      <<~LIST
        Presets: #{PRESETS.keys.join(', ')} (Light and Dark)
        Backgrounds: #{BACKGROUNDS.join(', ')}
        Accents: #{ACCENTS.join(', ')}
        Syntax: #{SYNTAX.join(', ')}
        Modes: light, dark, auto (pair)
        Legacy --color: #{LEGACY.join(', ')} (Air background)
      LIST
    end
  end

  # Shared by developer builds, named profiles and the managed shell.
  class Request
    include Catalog
    KEYS = (DIMENSIONS + %w[preset mode]).freeze
    attr_reader :tuples, :modes

    def self.options(parser, values, keys: KEYS + %w[color profile config])
      keys.each do |key|
        parser.on("--#{key} VALUE") do |value|
          raise Error, "duplicate --#{key}" if values.key?(key)
          values[key] = value
        end
      end
    end

    def self.csv(value)
      parts = value.split(",", -1).map(&:strip)
      raise Error, "expected a nonempty list" if parts.empty? || parts.include?("")
      parts.uniq
    end

    def initialize(options, default: Catalog::PRESETS.values, default_mode: "auto")
      options = options.dup
      check_keys(options, KEYS + %w[color all config profile])
      mode = options.delete("mode")
      if options.delete("all")
        raise Error, "--all accepts only mode, target and output filters" unless options.empty?
        @tuples = ALL
      elsif options.key?("color")
        colors = options.delete("color")
        raise Error, "--color cannot be combined with preset, profile or dimensions" unless options.empty?
        @tuples = self.class.csv(colors).map { |value| legacy(value) }
      elsif options.empty?
        @tuples = default
      else
        config, name = options.delete("config"), options.delete("profile")
        raise Error, "use --config and --profile together" if !!name != !!config
        raise Error, "--preset and --profile are exclusive" if name && options.key?("preset")
        base = name ? read_profile(config, name) : {}
        mode ||= base["mode"]
        @tuples = [resolve(options, name ? resolve(base) : nil)]
      end
      mode ||= default_mode
      @modes = mode == "auto" ? MODES : self.class.csv(mode).map { |m| validate(m, %w[light dark], "mode").to_sym }
    end

    def themes
      tuples.product(modes).map { |tuple, mode| Palettes.resolve(tuple, mode) }
    end

    private

    def check_keys(obj, allowed)
      raise Error, "expected an object" unless obj.is_a?(Hash)
      extra = obj.keys - allowed
      raise Error, "unknown keys: #{extra.join(', ')}" unless extra.empty?
    end

    def resolve(options, base = nil)
      if options.key?("preset")
        base = PRESETS.fetch(validate(options["preset"], PRESETS.keys, "preset"))
      end
      bg = validate(options.fetch("background", (base || PRESETS["air"]).first), BACKGROUNDS, "background")
      base ||= PRESETS.fetch(bg)
      accent = validate(options.fetch("accent", base[1]), ACCENTS, "accent")
      syntax = validate(options.fetch("syntax", base[2]), SYNTAX, "syntax")
      [bg, accent, syntax]
    end

    def read_profile(path, name)
      raise Error, "expected a JSON config file" unless !path.include?("\0") && File.file?(path) && File.size(path) <= 1_048_576
      data = JSON.parse(File.read(path))
      check_keys(data, ["profiles"])
      profiles = data["profiles"]
      raise Error, "profiles must be an object" unless profiles.is_a?(Hash)
      profiles.each do |key, obj|
        raise Error, "invalid profile name" unless key.match?(/\A[a-zA-Z][\w-]{0,63}\z/)
        check_keys(obj, KEYS)
        validate(obj["mode"], %w[light dark auto], "mode") if obj.key?("mode")
        resolve(obj)
      end
      profiles.fetch(name) { raise Error, "unknown profile: #{name}" }
    rescue JSON::ParserError, SystemCallError => error
      raise Error, "cannot read profile: #{error.message}"
    end
  end
end
