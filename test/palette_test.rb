# frozen_string_literal: true

require_relative "test_helper"

class PaletteTest < Minitest::Test
  def test_public_catalog_and_full_matrix
    presets = Lacold.themes
    assert_equal %w[pure air paper sage rainbow].product(%i[light dark]), presets.map { |t| [t.preset, t.mode] }
    all = Lacold.themes(all: true)
    assert_equal 108, all.uniq(&:id).size
    assert_equal 54, all.uniq(&:family_id).size
    assert_equal Lacold::Catalog::ALL.product(Lacold.modes), all.map { |t| [t.tuple, t.mode] }
    all.group_by(&:family_id).each_value do |light, dark|
      assert_equal light.tuple, dark.tuple
      assert_equal light.family_name, dark.family_name
    end
    presets.each do |theme|
      assert_equal theme.to_h, all.find { |t| t.id == theme.id }.to_h
    end
  end

  def test_air_regression_and_paper_berry
    light, dark = Lacold.themes(colors: ["blue"])
    assert_equal ["lacold-air", "Lacold Air"], [light.family_id, light.family_name]
    assert_equal Lacold::Palettes::AIR_LIGHT, light.neutrals
    assert_equal Lacold::Palettes::AIR_DARK, dark.neutrals
    assert_equal %w[#F7F7F7 #46484A #3874AC #5280A9 #DCE8F3], [light.bg,light.fg,light.primary,light.accent_secondary,light.selection]
    assert_equal %w[#1E1F20 #CACBCC #6899C2 #7E9EB8 #344657], [dark.bg,dark.fg,dark.primary,dark.accent_secondary,dark.selection]
    assert_equal %w[#A23B72 #D47BA8], Lacold.themes(accent: "pink").map(&:primary)
    assert_equal [%w[#B32C5A #91506B], %w[#E982A1 #C994A2]], Lacold.themes(background: "paper").map { |t| [t.primary,t.accent_secondary] }
    assert_equal "sage", Lacold.themes(background: "sage").first.preset
    assert_equal "air", Lacold.themes(colors: ["rainbow"]).first.background
    assert_equal "paper", Lacold.themes(preset: "rainbow").first.background
  end

  def test_all_authored_colors_are_valid_and_readable
    assert Lacold::Validator.new.validate!
    Lacold.themes(all: true).each do |theme|
      assert_equal theme.primary, theme.caret
      assert_equal 16, theme.ansi.size
      assert_equal theme.to_h, JSON.parse(JSON.generate(theme.to_h))
      assert_operator Lacold::Color.contrast(theme.muted,theme.bg), :>=, 3.0
    end
  end

  def test_independent_dimensions
    Lacold.backgrounds.product(Lacold.modes).each do |paper, mode|
      variants = Lacold::Catalog::ACCENTS.map { |a| Lacold.themes(background: paper, accent: a, syntax: "rainbow", modes: [mode]).first }
      assert_equal 1, variants.map(&:syntax).uniq.size
      assert_equal 1, variants.map(&:semantics).uniq.size
      assert_equal 1, variants.map(&:ansi).uniq.size
      assert_equal 6, variants.map(&:primary).uniq.size
      rainbow = variants.first
      assert_equal 9, rainbow.spectrum.values.uniq.size
      assert_equal %i[red orange yellow green cyan blue violet ink gray], rainbow.spectrum.keys
      assert_equal rainbow.spectrum.values, rainbow.syntax.values_at(:keyword,:parameter,:string,:function,:type,:macro,:number,:variable,:operator)
      assert_equal rainbow.fg, rainbow.syntax[:property]
      assert_equal(mode == :light ? "#1F7329" : "#8AC990", rainbow.syntax.fetch(:method))
      assert_equal rainbow.syntax.fetch(:function), rainbow.syntax.fetch(:definition)
      assert_equal rainbow.fg, rainbow.syntax[:namespace]
      assert_equal rainbow.fg, rainbow.caret
      refute_equal rainbow.fg, rainbow.syntax[:keyword]
    end
    pure = Lacold.themes(background: "sage", accent: "orange", syntax: "pure")
    assert_equal pure.map(&:syntax), Lacold.themes(background: "sage", accent: "pink", syntax: "pure").map(&:syntax)
    refute_equal pure.first.primary, pure.first.syntax.fetch(:keyword)
    refute_equal pure.first.bg, Lacold.themes(preset: "pure").first.bg
  end

  def test_pure_including_rendered_colors
    pair = Lacold.themes(preset: "pure")
    assert_equal pair.map(&:to_h), Lacold.themes(background: "air",accent: "none",syntax: "pure").map(&:to_h)
    pair.each do |t|
      refute_equal t.red, t.orange
      assert_equal t.strong, t.syntax[:definition]
      assert_equal t.fg, t.syntax[:function]
      (t.colors.values + t.ansi.values).each { |v| assert_equal 1, Lacold::Color.rgb(v).uniq.size }
    end
    Lacold::Adapters.all.each do |adapter|
      adapter.render(pair).each do |file|
        next if file.path.end_with?(".md", ".txt", ".png")
        file.content.scan(/#([0-9a-f]{6})(?:[0-9a-f]{2})?\b/i).flatten.each do |rgb|
          assert_equal 1, rgb.scan(/../).uniq.size, "#{file.path} #{rgb}"
        end
      end
    end
  end
end
