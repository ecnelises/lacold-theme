# frozen_string_literal: true

module Lacold
  module Palettes
    MODES = Catalog::MODES

    AIR_LIGHT = {
      bg: "#F7F7F7", surface: "#F2F2F1", raised: "#ECEDEB",
      line: "#F3F4F2", border: "#DADBDA",
      fg: "#46484A", secondary: "#65686B", muted: "#878A8D", faint: "#AEB1B3",
      line_nr: "#AEB1B3", line_nr_active: "#65686B", whitespace: "#AEB1B3"
    }.freeze

    AIR_DARK = {
      bg: "#1E1F20", surface: "#242526", raised: "#2A2C2F",
      line: "#272829", border: "#34373B",
      fg: "#CACBCC", secondary: "#9B9D9F", muted: "#6C6E70", faint: "#505254",
      line_nr: "#4F5256", line_nr_active: "#9B9D9F", whitespace: "#4F5256"
    }.freeze

    # Status colors are deliberately independent from the selected accent.
    # They are rare, functional annotations: diagnostics, diffs, search,
    # terminal ANSI colors, and shell state. The cursor follows the selected
    # accent instead. This is the part of the original
    # iA configuration that should remain legible even in a non-blue variant.
    SEMANTIC_LIGHT = {
      blue: "#3874AC", blue_bright: "#5280A9", selection_fg: "#2F3133", tab_bg: "#F5F5F3",
      red: "#AA4949", red_bright: "#B65A5A", red_wash: "#F3DCDD",
      orange: "#9D5419", orange_bright: "#B46A30", orange_wash: "#F5E1D2",
      yellow: "#7E6000", yellow_bright: "#94720A", yellow_wash: "#F4EBC5",
      green: "#417553", green_bright: "#528364", green_wash: "#DDEBDD",
      purple: "#705B9D", purple_bright: "#806BAA", purple_wash: "#E8E0F1",
      cyan: "#4D7D86", cyan_bright: "#5E8D96",
      terminal_black: "#2F3133", terminal_bright_black: "#878A8D",
      terminal_white: "#D7D9D7", terminal_bright_white: "#FAFAF9"
    }.freeze

    SEMANTIC_DARK = {
      blue: "#6899C2", blue_bright: "#7E9EB8", selection_fg: "#DCDDDE", tab_bg: "#232528",
      red: "#D57171", red_bright: "#DF8585", red_wash: "#492E31",
      orange: "#D58446", orange_bright: "#E19A62", orange_wash: "#493429",
      yellow: "#CCA643", yellow_bright: "#D8B75C", yellow_wash: "#4A4024",
      green: "#71A482", green_bright: "#85B494", green_wash: "#2D4235",
      purple: "#A18BCF", purple_bright: "#B09BDD", purple_wash: "#3B3149",
      cyan: "#75A7AF", cyan_bright: "#89B7BE",
      terminal_black: "#292B2E", terminal_bright_black: "#76797D",
      terminal_white: "#BEC0C2", terminal_bright_white: "#E7E8E9"
    }.freeze

    ACCENTS = {
      "blue" => {
        light: {
          strong: "#2E679B", primary: "#3874AC", secondary: "#5280A9", faint: "#85ADD0",
          wash: "#DCEAF4", selection: "#DCE8F3", inactive_selection: "#E8ECEF", bracket: "#E2EAF0"
        },
        dark: {
          strong: "#82B5DE", primary: "#6899C2", secondary: "#7E9EB8", faint: "#506F89",
          wash: "#293C4D", selection: "#344657", inactive_selection: "#2D3339", bracket: "#30404D"
        }
      },
      "pink" => {
        light: {
          strong: "#8D245E", primary: "#A23B72", secondary: "#9A5B79", faint: "#C58CAB",
          wash: "#F1DFE9", selection: "#EDD4E2", inactive_selection: "#EEE7EA", bracket: "#EBDCE5"
        },
        dark: {
          strong: "#E493BA", primary: "#D47BA8", secondary: "#C58AA6", faint: "#82556C",
          wash: "#49303D", selection: "#563548", inactive_selection: "#352C31", bracket: "#49323F"
        }
      },
      "green" => {
        light: {
          strong: "#236443", primary: "#2F7653", secondary: "#4D7B63", faint: "#82AE97",
          wash: "#DCEAE2", selection: "#D3E7DC", inactive_selection: "#E5EBE7", bracket: "#D9E8DF"
        },
        dark: {
          strong: "#8BC29F", primary: "#75AC8D", secondary: "#86A995", faint: "#517663",
          wash: "#2D4135", selection: "#34513F", inactive_selection: "#2D3530", bracket: "#30483A"
        }
      },
      "purple" => {
        light: {
          strong: "#5D428D", primary: "#6F55A3", secondary: "#7C689D", faint: "#A997C8",
          wash: "#E8E2F1", selection: "#E1D8ED", inactive_selection: "#EAE7ED", bracket: "#E4DDED"
        },
        dark: {
          strong: "#B9A4E6", primary: "#A18BCF", secondary: "#AD9BCB", faint: "#6C5E88",
          wash: "#3B3149", selection: "#493C5D", inactive_selection: "#322E37", bracket: "#40364F"
        }
      },
      "orange" => {
        light: {
          strong: "#843D0C", primary: "#9A4D16", secondary: "#8B6345", faint: "#C18C65",
          wash: "#F3E2D6", selection: "#EED9C9", inactive_selection: "#EEE8E4", bracket: "#EADFD7"
        },
        dark: {
          strong: "#E7A16D", primary: "#D78A50", secondary: "#C99570", faint: "#8B6045",
          wash: "#493429", selection: "#563B2C", inactive_selection: "#352F2B", bracket: "#49372D"
        }
      },
    }.freeze

    PAPERS = {
      "paper" => {
        light: %w[FBF6E9 F5EFDF EFE8D8 F6F0E2 DDD5C3 525B5F 69716F 85877D],
        dark:  %w[26231F 2D2924 353029 312C25 433C33 D6CDBD ACA393 82786A]
      },
      "sage" => {
        light: %w[EFF8ED E8F1E6 E1EBDF EAF3E8 CFDCCF 4D5955 65736C 829087],
        dark:  %w[1D2521 232D28 2A352F 26312B 35443C C7D4CC 9EAEA4 71847A]
      },
      "mono" => {
        light: %w[F8F8F8 F0F0F0 EAEAEA F3F3F3 DADADA 3B3B3B 585858 6B6B6B],
        dark:  %w[1E1E1E 272727 303030 252525 383838 CFCFCF B1B1B1 929292]
      }
    }.freeze
    BERRY = {light: %w[#B32C5A #91506B], dark: %w[#E982A1 #C994A2]}.freeze
    RAINBOW = {
      light: %w[#C51459 #B44909 #896100 #477500 #006E83 #365DA8 #7741BF],
      dark: %w[#F0719A #E982A1 #DCC477 #A7CC69 #70C9D8 #86AEED #B89BE8]
    }.freeze
    # A cooler green keeps method chains distinct from lime free calls and plain properties.
    RAINBOW_METHOD = {light: "#1F7329", dark: "#8AC990"}.freeze
    SEMANTICS = {light: SEMANTIC_LIGHT, dark: SEMANTIC_DARK}.freeze

    module_function

    def resolve(tuple, mode, overrides: {})
      background, name, profile = tuple
      strict = tuple == Catalog::PRESETS["pure"]
      paper = strict ? "mono" : background
      ink = neutrals(paper, mode).merge(overrides.fetch(:neutrals, {}))
      ui = accent(paper, mode, name, ink).merge(overrides.fetch(:accent, {}))
      feedback = semantics(paper, mode, ink).merge(overrides.fetch(:semantics, {}))
      spectrum = profile == "rainbow" ? rainbow(mode, ink).merge(overrides.fetch(:spectrum, {})) : {}
      syntax = syntax_colors(profile, mode, ink, ui, spectrum, strict).merge(overrides.fetch(:syntax, {}))
      Theme.new(tuple: tuple, mode: mode, neutrals: ink, accent: ui,
                semantics: feedback, spectrum: spectrum, syntax: syntax)
    end

    def neutrals(paper, mode)
      return mode == :light ? AIR_LIGHT : AIR_DARK if paper == "air"
      values = PAPERS.fetch(paper).fetch(mode).map { |v| "##{v}" }
      base = %i[bg surface raised line border fg secondary muted].zip(values).to_h
      faint = Color.mix(base[:bg], base[:muted], 0.65)
      base.merge(faint: faint, line_nr: faint, line_nr_active: base[:secondary], whitespace: faint)
    end

    def accent(paper, mode, name, ink)
      bg, fg = ink.values_at(:bg, :fg)
      dark = mode == :dark
      source = ACCENTS.dig(name, mode)
      return source if paper == "air" && source
      primary, secondary = source ? source.values_at(:primary, :secondary) : [fg, ink[:secondary]]
      primary, secondary = BERRY[mode] if paper == "paper" && name == "pink"
      primary = Color.readable(primary, bg)
      strong = Color.mix(primary, dark ? "#FFFFFF" : "#000000", 0.18)
      selection = Color.mix(bg, primary, dark ? 0.28 : 0.16)
      if paper == "mono"
        primary = strong = dark ? "#F7F7F7" : "#171717"
        selection = dark ? "#4A4A4A" : "#D7D7D7"
      end
      {
        strong: strong, primary: primary, secondary: Color.readable(secondary, bg, 3.8),
        faint: Color.mix(bg, primary, 0.60), wash: Color.mix(bg, primary, dark ? 0.18 : 0.11),
        selection: selection, inactive_selection: Color.mix(bg, selection, 0.56),
        bracket: Color.mix(bg, selection, 0.74)
      }
    end

    def semantics(paper, mode, ink)
      colors = SEMANTICS.fetch(mode).dup
      return colors if paper == "air"
      dark = mode == :dark
      bg, fg = ink.values_at(:bg, :fg)
      colors[:tab_bg] = Color.mix(bg, ink[:surface], 0.65)
      colors[:selection_fg] = Color.mix(fg, dark ? "#FFFFFF" : "#000000", 0.28)
      if paper == "mono"
        tones = dark ? %w[FA B2 CD A1 DC BF E4 27 77 CC EE] : %w[18 52 64 41 34 5A 2A 28 77 D8 FA]
        %i[red orange yellow green purple cyan blue terminal_black terminal_bright_black terminal_white terminal_bright_white].zip(tones) do |key, tone|
          colors[key] = "##{tone * 3}"
        end
      end
      %i[red orange yellow green purple cyan blue].each do |key|
        colors[key] = Color.readable(colors[key], bg)
        colors[:"#{key}_bright"] = Color.mix(colors[key], "#FFFFFF", 0.14) if paper == "mono"
        wash = :"#{key}_wash"
        colors[wash] = Color.mix(bg, colors[key], dark ? 0.16 : 0.12) if colors.key?(wash)
      end
      colors
    end

    def rainbow(mode, ink)
      lanes = RAINBOW.fetch(mode).map { |value| Color.readable(value, ink[:bg]) }
      %i[red orange yellow green cyan blue violet].zip(lanes).to_h
        .merge(ink: ink[:fg], gray: Color.readable(ink[:secondary], ink[:bg]))
    end

    def syntax_colors(profile, mode, ink, ui, spectrum, strict)
      fg, bg = ink.values_at(:fg, :bg)
      gray = Color.readable(ink[:secondary], bg)
      method_color = fg
      case profile
      when "pure"
        keyword = type = macro = definition = strict ? ui[:strong] : Color.mix(fg, mode_endpoint(bg), 0.38)
        function = parameter = fg
        number = string = gray
      when "ink"
        keyword = ui[:primary]
        type = macro = Color.readable(ui[:secondary], bg)
        function = definition = parameter = number = string = fg
      when "rainbow"
        keyword, parameter, string, function, type, macro, number = spectrum.values_at(:red, :orange, :yellow, :green, :cyan, :blue, :violet)
        definition = function
        method_color = Color.readable(RAINBOW_METHOD.fetch(mode), bg)
        fg, gray = spectrum.values_at(:ink, :gray)
      end
      {
        keyword: keyword, type: type, builtin: type, function: function, definition: definition,
        method: method_color,
        parameter: parameter, string: string, regexp: string, constant: number, number: number,
        label: fg, symbol: fg, tag: keyword, attribute: macro, decorator: macro, macro: macro,
        preprocessor: macro, property: fg, escape: macro, variable: fg, namespace: fg,
        operator: gray, punctuation: gray, link: keyword
      }
    end

    def mode_endpoint(bg)
      Color.luminance(bg) < 0.179 ? "#FFFFFF" : "#000000"
    end
  end
end
