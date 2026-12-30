# frozen_string_literal: true

module Lacold
  class Validator
    attr_reader :adapters

    def initialize(adapters: Adapters.all)
      @adapters = adapters
    end

    def validate!
      [ [Lacold.themes, Catalog::PRESETS.values], [Lacold.themes(all: true), Catalog::ALL] ].each do |themes, expected|
        validate_theme_matrix!(themes, expected)
        themes.each { |theme| validate_theme!(theme) }
        adapters.each do |adapter|
          files, = Artifacts.render(adapter, themes)
          files.each { |file| Artifacts.safe_path!(file.path) }
          raise Error, "duplicate #{adapter.id} output" unless files.uniq(&:path).size == files.size
          validate_extension!(files, themes) if adapter.id == "vscode"
        end
      end
      true
    end

    private

    def validate_theme_matrix!(themes, expected)
      actual = themes.map { |t| [t.tuple, t.mode] }
      raise Error, "incorrect theme matrix" unless actual.sort == expected.product(Catalog::MODES).sort
      raise Error, "duplicate theme IDs" unless themes.uniq(&:id).size == themes.size
      themes.group_by(&:family_id).each_value do |pair|
        raise Error, "invalid family" unless pair.uniq(&:tuple).size == 1 && pair.size == 2
      end
    end

    def validate_extension!(files, themes)
      entries = files.to_h { |file| [file.path, file.content] }
      package = JSON.parse(entries.fetch("vscode/package.json"))
      refs = package.fetch("contributes").fetch("themes")
      raise Error, "wrong contribution order" unless refs.map { |ref| ref["label"] } == themes.map(&:name)
      refs.zip(themes).each do |ref, theme|
        path = "./themes/#{theme.id}-color-theme.json"
        raise Error, "bad extension path" unless ref["path"] == path
        data = JSON.parse(entries.fetch("vscode/#{path.delete_prefix('./')}"))
        raise Error, "wrong VS Code theme" unless data["name"] == theme.name && data["type"] == theme.mode.to_s
      end
    end

    def validate_theme!(theme)
      theme.colors.each do |key, value|
        raise Error, "#{theme.id} invalid #{key}" unless Color.valid?(value)
        if theme.preset == "pure" && Color.rgb(value).uniq.size != 1
          raise Error, "chromatic #{key} in #{theme.id}"
        end
      end
      %i[bg surface raised line selection inactive_selection].each do |bg|
        contrast!(theme, "fg/#{bg}", theme.fg, theme.public_send(bg))
      end
      %i[primary red orange green].each { |key| contrast!(theme, key, theme.public_send(key), theme.bg) }
      contrast!(theme, "accent secondary", theme.accent_secondary, theme.bg, 3.8)
      contrast!(theme, "secondary", theme.secondary, theme.bg, 3.0)
      contrast!(theme, "selected text", theme.selection_fg, theme.selection)
      contrast!(theme, "button", theme.button_text, theme.primary)
      contrast!(theme, "button hover", theme.button_text, theme.strong)
      contrast!(theme, "hover", theme.fg, Color.mix(theme.bg, theme.selection, 128 / 255.0))
      theme.syntax.each { |role, value| contrast!(theme, "syntax #{role}", value, theme.bg) }
      theme.spectrum.each { |role, value| contrast!(theme, "spectrum #{role}", value, theme.bg) }
    end

    def contrast!(theme, label, fg, bg, minimum = 4.5)
      ratio = Color.contrast(fg, bg)
      raise Error, "#{theme.id} #{label} contrast #{ratio.round(2)} below #{minimum}" if ratio < minimum
    end
  end
end
