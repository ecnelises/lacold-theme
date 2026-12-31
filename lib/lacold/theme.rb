# frozen_string_literal: true

module Lacold
  class Theme
    attr_reader :tuple, :mode, :neutrals, :accent, :semantics, :spectrum, :syntax

    def initialize(tuple:, mode:, neutrals:, accent:, semantics:, spectrum: {}, syntax: {})
      @tuple = tuple.freeze
      @mode = mode
      @neutrals = neutrals.freeze
      @accent = accent.freeze
      @semantics = semantics.freeze
      @spectrum = spectrum.freeze
      @syntax = syntax.freeze
      freeze
    end

    def method_missing(name, *arguments)
      return neutrals[name] if arguments.empty? && neutrals.key?(name)
      return accent[name] if arguments.empty? && accent.key?(name)
      return semantics[name] if arguments.empty? && semantics.key?(name)

      super
    end

    def respond_to_missing?(name, include_private = false)
      neutrals.key?(name) || accent.key?(name) || semantics.key?(name) || super
    end

    def dark?
      mode == :dark
    end

    def background = tuple[0]
    def accent_name = tuple[1]
    def syntax_profile = tuple[2]
    def preset = Catalog::PRESETS.key(tuple)
    def family_id = "lacold-#{Catalog.family(tuple)}"
    def id = "#{family_id}-#{mode}"
    def family_name = "Lacold #{Catalog.family(tuple).split('-').map(&:capitalize).join(' ')}"
    def name = "#{family_name} #{mode.to_s.capitalize}"

    def bold_structure? = syntax_profile == "pure"
    def button_text = Color.readable(bg, primary)
    def secondary = neutrals.fetch(:secondary)
    def faint = neutrals.fetch(:faint)
    def strong = accent.fetch(:strong)

    def accent_secondary
      accent.fetch(:secondary)
    end

    def accent_faint
      accent.fetch(:faint)
    end

    def caret
      primary
    end

    def syntax_color(role, fallback)
      syntax.fetch(role, fallback)
    end

    def ansi
      {
        black: terminal_black,
        red: red,
        green: green,
        yellow: yellow,
        blue: blue,
        magenta: purple,
        cyan: cyan,
        white: terminal_white,
        bright_black: terminal_bright_black,
        bright_red: red_bright,
        bright_green: green_bright,
        bright_yellow: yellow_bright,
        bright_blue: blue_bright,
        bright_magenta: purple_bright,
        bright_cyan: cyan_bright,
        bright_white: terminal_bright_white
      }
    end

    def colors
      neutrals
        .merge(accent.transform_keys { |key| :"accent_#{key}" })
        .merge(semantics.transform_keys { |key| :"semantic_#{key}" })
        .merge(spectrum.transform_keys { |key| :"spectrum_#{key}" })
        .merge(syntax.transform_keys { |key| :"syntax_#{key}" })
    end

    def to_h
      {
        "id" => id, "name" => name, "background" => background,
        "family_id" => family_id, "preset" => preset, "mode" => mode.to_s,
        "accent_name" => accent_name, "syntax_profile" => syntax_profile,
        "bold_structure" => bold_structure?, "ansi" => ansi.transform_keys(&:to_s),
        "neutrals" => neutrals.transform_keys(&:to_s),
        "accent" => accent.transform_keys(&:to_s),
        "semantics" => semantics.transform_keys(&:to_s),
        "spectrum" => spectrum.transform_keys(&:to_s),
        "syntax" => syntax.transform_keys(&:to_s)
      }
    end

    def textmate_settings
      [
        ["Comments", %w[comment punctuation.definition.comment], muted, "italic"],
        ["Keywords and storage", %w[keyword storage.type storage.modifier keyword.control keyword.operator.expression], syntax_color(:keyword, primary), bold_structure? ? "bold" : nil],
        ["Types and classes", %w[entity.name.type entity.name.class support.type support.class variable.language], syntax_color(:type, accent_secondary), nil],
        ["Namespaces", %w[entity.name.namespace], syntax.fetch(:namespace), nil],
        ["Macros", %w[entity.name.function.preprocessor entity.name.function.macro meta.preprocessor], syntax_color(:macro, accent_secondary), nil],
        ["Functions", %w[entity.name.function support.function meta.function-call.generic.python], syntax.fetch(:function), nil],
        ["Method calls", [
          "entity.name.function.member", "support.function.method",
          "meta.method-call entity.name.function", "meta.member.access.python meta.function-call.generic.python"
        ], syntax.fetch(:method), nil],
        # A C++ meta.function.definition includes the entire body. Only style the name.
        ["Definitions", [
          "entity.name.function.definition", "entity.name.function.declaration",
          "meta.definition.function entity.name.function", "meta.definition.method entity.name.function",
          "meta.function.declaration entity.name.function", "meta.method.identifier.java entity.name.function",
          "meta.function.definition.rust entity.name.function.rust", "meta.function.python entity.name.function.python"
        ], syntax.fetch(:definition), bold_structure? ? "bold" : nil],
        ["Parameters", %w[variable.parameter], syntax.fetch(:parameter), "italic"],
        ["Variables", %w[variable], syntax_color(:variable, fg), nil],
        ["Properties and object keys", %w[variable.other.property meta.object-literal.key support.variable.property], syntax_color(:property, fg), nil],
        ["Strings", %w[string], syntax_color(:string, fg), nil],
        ["Numbers", %w[constant.numeric], syntax_color(:number, fg), nil],
        ["Constants and symbols", %w[constant.language constant.character constant.other], syntax_color(:constant, fg), nil],
        ["Tags", %w[entity.name.tag], syntax_color(:tag, primary), nil],
        ["Attributes and decorators", %w[entity.other.attribute-name meta.decorator entity.name.function.decorator punctuation.decorator], syntax_color(:attribute, primary), nil],
        ["Punctuation and operators", %w[punctuation keyword.operator meta.brace meta.delimiter], syntax_color(:operator, self.secondary), nil],
        ["Markdown headings", %w[markup.heading entity.name.section], selection_fg, "bold"],
        ["Markdown emphasis", %w[markup.bold], selection_fg, "bold"],
        ["Markdown italic", %w[markup.italic], fg, "italic"],
        ["Links", %w[markup.underline.link string.other.link meta.link], syntax_color(:link, primary), "underline"],
        ["Deprecated", %w[invalid.deprecated], muted, "strikethrough"],
        ["Invalid", %w[invalid invalid.illegal], red, "underline"],
        ["Diff added", %w[markup.inserted], green, nil],
        ["Diff changed", %w[markup.changed], primary, nil],
        ["Diff deleted", %w[markup.deleted], red, nil]
      ]
    end
  end
end
