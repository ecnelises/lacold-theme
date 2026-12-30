# frozen_string_literal: true

module Lacold
  # Project each request onto the roles supported by the target. The same
  # representative is used for a single download and a full matrix build.
  module Artifacts
    NO_SYNTAX = %w[iterm2 terminal-app kitty fzf nano tmux zellij agy btop gnome-terminal windows-terminal konsole].freeze
    ADAPTIVE = %w[fish iterm2 opencode vim kitty].freeze
    module_function

    def signature(theme)
      [theme.mode, theme.neutrals, theme.accent, theme.semantics]
    end

    def representative(id, theme)
      return theme unless NO_SYNTAX.include?(id)
      @canonical ||= begin
        ordered = Lacold.themes(all: true).sort_by { |t| [t.preset ? 0 : 1, t.syntax_profile == "ink" ? 0 : 1, t.id] }
        ordered.each_with_object({}) { |t, index| index[signature(t)] ||= t }
      end
      @canonical.fetch(signature(theme), theme)
    end

    def render(adapter, themes)
      chosen = themes.to_h { |t| [t.id, representative(adapter.id, t)] }
      files = adapter.render(chosen.values.uniq(&:id))
      paths = files.map(&:path)
      aliases = chosen.transform_values do |t|
        key = adapter.id == "coteditor" ? t.name : t.id
        matches = paths.select do |path|
          path.include?(key) || path.include?("/#{t.family_id}.") ||
            path.include?("/auto/#{t.family_id}/") || path == "agy/terminal.json"
        end
        raise Error, "#{adapter.id} omitted #{t.id}" if matches.empty?
        matches.sort
      end
      [files, aliases]
    end

    def safe_path!(relative)
      unless relative.is_a?(String) && relative.split("/", -1).all? { |part| part.match?(/\A[\w\[\]-][\w. \[\]-]*\z/) }
        raise Error, "unsafe artifact path: #{relative.inspect}"
      end
      relative
    end
  end
end
