# frozen_string_literal: true

require_relative "test_helper"
require "lacold/shell"
require "lacold/json_settings"
require "open3"

class ShellTest < Minitest::Test
  def setup
    @home = Dir.mktmpdir("lacold home '")
    @environment = {
      "HOME" => @home, "XDG_CONFIG_HOME" => "#{@home}/.config",
      "XDG_DATA_HOME" => "#{@home}/.local/share", "XDG_STATE_HOME" => "#{@home}/.local/state",
      "LACOLD_STATE_HOME" => "#{@home}/state", "CODEX_HOME" => "#{@home}/.codex",
      "BAT_CONFIG_DIR" => "#{@home}/.config/bat", "LACOLD_SKIP_RELOAD" => "1",
      "LACOLD_APPEARANCE" => "dark", "PATH" => "#{File.dirname(RbConfig.ruby)}:#{ENV.fetch('PATH')}"
    }
    @previous = @environment.to_h { |key, _| [key, ENV[key]] }
    ENV.update(@environment)
  end

  def teardown
    @previous.each { |key, value| value.nil? ? ENV.delete(key) : ENV[key] = value }
    FileUtils.remove_entry(@home)
  end

  def run_lacold(*args, success: true)
    output, errors = StringIO.new, StringIO.new
    status = Lacold::Shell.run(args, out: output, err: errors)
    assert_equal(success ? 0 : 1, status, errors.string)
    success ? output.string : errors.string
  end

  def write(path, content)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, content)
  end

  def state
    JSON.parse(File.read("#{@home}/state/state.json"))
  end

  def test_source_and_list_do_not_write_configuration
    output = run_lacold("list")
    Lacold::Adapters.ids.each { |id| assert_includes output, id }
    assert_includes run_lacold("show", "codex"), "accent_primary"
    refute File.exist?("#{@home}/state")
  end

  def test_all_targets_install_switch_override_and_remove_restore_originals
    original = "# user options\n[tui]\nnotifications = false\ntheme = 'other'\n\n[projects]\n"
    write("#{@home}/.codex/config.toml", original)
    run_lacold("install", "all", "--color", "orange")
    assert_equal Lacold::Adapters.ids.sort, state.fetch("items").keys.sort
    assert_includes File.read("#{@home}/.codex/config.toml"), 'theme = "lacold-air-orange-ink-dark"'
    assert_equal 0o600, File.stat("#{@home}/state/state.json").mode & 0o777
    run_lacold("use", "all", "pink", "light")
    assert_includes File.read("#{@home}/.config/kitty/dark-theme.auto.conf"), "Lacold Air Pink Ink Light"
    run_lacold("set", "all", "bg", "#112233", "--mode", "dark")
    assert_includes File.read("#{@home}/.config/kitty/themes/lacold-air-pink-ink-dark.conf"), "background #112233"
    refute_includes File.read("#{@home}/.config/kitty/themes/lacold-air-pink-ink-light.conf"), "background #112233"
    run_lacold("reset", "all", "bg")
    refute_includes File.read("#{@home}/.config/kitty/themes/lacold-air-pink-ink-dark.conf"), "background #112233"
    run_lacold("remove", "all")
    assert_empty state.fetch("items")
    assert_empty state.fetch("files")
    assert_equal original, File.read("#{@home}/.codex/config.toml")
    refute File.exist?("#{@home}/.config/kitty/themes/lacold-air-pink-ink-dark.conf")
  end

  def test_invalid_request_and_external_edits_leave_all_files_unchanged
    run_lacold("install", "kitty")
    original_state = File.read("#{@home}/state/state.json")
    original_theme = File.read("#{@home}/.config/kitty/themes/lacold-air-dark.conf")
    run_lacold("set", "kitty", "bg", "$(touch bad)", success: false)
    run_lacold("set", "kitty", "nonsense", "#123456", success: false)
    run_lacold("use", "all", "missing", success: false)
    path = "#{@home}/.config/kitty/kitty.conf"
    File.open(path, "a") { |file| file.puts "# user edit" }
    assert_includes run_lacold("use", "kitty", "green", success: false), "changed outside lacold"
    assert_includes run_lacold("remove", "kitty", success: false), "preserved modified file"
    assert_equal original_state, File.read("#{@home}/state/state.json")
    assert_equal original_theme, File.read("#{@home}/.config/kitty/themes/lacold-air-dark.conf")
    assert_includes File.read(path), "# user edit"
  end

  def test_migration_is_bounded_idempotent_and_retains_backups
    old = "#{@home}/.config/emacs/user-lisp/workbench/themes/lacold-air-blue-light-theme.el"
    write(old, "(deftheme lacold-air-blue-light)\n(provide-theme 'lacold-air-blue-light)\n")
    write("#{old}c", "\x00compiled lacold-air-blue-light\xFF".b)
    write("#{@home}/.config/vim/colors/lacold-blue.vim", "let g:colors_name = 'lacold-blue'\n")
    config = "#{@home}/.config/vim/config/colors.vim"
    write(config, "vim9script\nexecute 'colorscheme lacold-air-blue-' .. mode\n")
    untouched = "#{@home}/.config/unrelated.txt"
    write(untouched, "lacold-air-blue-dark")
    assert_includes run_lacold("migrate", "--dry-run"), "Would migrate"
    assert File.file?(old)
    refute File.exist?("#{@home}/state/state.json")
    run_lacold("migrate")
    renamed = old.sub("lacold-air-blue-", "lacold-air-")
    assert File.file?(renamed)
    refute File.exist?(old)
    refute File.exist?("#{old}c")
    refute File.exist?("#{renamed}c"), "compiled bytes must never be text-rewritten"
    assert_includes File.read(renamed), "deftheme lacold-air-light"
    assert_includes File.read(config), "&background = mode\n    colorscheme lacold-air"
    assert_equal "lacold-air-blue-dark", File.read(untouched)
    assert state.fetch("migrations").fetch(old).fetch("original")
    refute_includes run_lacold("migrate"), "Migrate:"
    run_lacold("install", "emacs")
    run_lacold("remove", "emacs")
    assert File.file?(renamed), "removal must restore migrated themes"
  end

  def test_migration_collision_aborts_before_writing
    directory = "#{@home}/.config/kitty/themes"
    write("#{directory}/lacold-air-blue-dark.conf", "old")
    write("#{directory}/lacold-air-dark.conf", "different")
    assert_includes run_lacold("migrate", success: false), "collision"
    assert_equal "old", File.read("#{directory}/lacold-air-blue-dark.conf")
    refute File.exist?("#{@home}/state/state.json")
  end

  def test_three_shells_keep_session_state_and_restore_options
    root = File.expand_path("..", __dir__)
    %w[bash zsh fish].each do |shell|
      flags = shell == "fish" ? ["--no-config"] : shell == "zsh" ? ["-f"] : ["--noprofile", "--norc"]
      script = if shell == "fish"
        <<~FISH
          set -gx FZF_DEFAULT_OPTS '--height=40% --bind="ctrl-x:abort"'
          set -gx BAT_THEME original
          source #{Shellwords.escape("#{root}/lacold.fish")}
          lacold install fzf --color orange
          lacold install bat
          lacold use fzf pink light
          lacold reload fzf
          echo OPTIONS:$FZF_DEFAULT_OPTS
          echo BAT:$BAT_THEME
          lacold remove all
          echo RESTORED:$FZF_DEFAULT_OPTS
          echo BATRESTORED:$BAT_THEME
          functions -q lacold
        FISH
      else
        <<~SH
          export FZF_DEFAULT_OPTS='--height=40% --bind="ctrl-x:abort"'
          export BAT_THEME=original
          source #{Shellwords.escape("#{root}/lacold.#{shell}")}
          lacold install fzf --color orange
          lacold install bat
          lacold use fzf pink light
          lacold reload fzf
          echo "OPTIONS:$FZF_DEFAULT_OPTS"
          echo "BAT:$BAT_THEME"
          lacold remove all
          echo "RESTORED:$FZF_DEFAULT_OPTS"
          echo "BATRESTORED:$BAT_THEME"
          typeset -f lacold >/dev/null
        SH
      end
      output, errors, status = Open3.capture3(@environment, shell, *flags, "-c", script)
      assert status.success?, "#{shell}: #{errors}\n#{output}"
      assert_empty errors, "#{shell}: #{errors}"
      assert_includes output, 'RESTORED:--height=40% --bind="ctrl-x:abort"'
      assert_includes output, "BAT: lacold-air-dark".delete(" ")
      assert_includes output, "BATRESTORED:original"
      options = output.lines.find { |line| line.start_with?("OPTIONS:") }
      assert_equal 1, options.scan("--color=").size, "#{shell}: refresh must not accumulate flags"
    end
  end

  def test_fish_native_theme_applies_in_current_session
    root = File.expand_path("..", __dir__)
    script = "set -g fish_color_command ABCDEF --bold; source #{Shellwords.escape("#{root}/lacold.fish")}; lacold install fish --color orange --mode dark; echo COLOR:$fish_color_command; lacold set fish accent_primary '#123456'; echo CHANGED:$fish_color_command; lacold remove fish; echo RESTORED:$fish_color_command"
    output, errors, status = Open3.capture3(@environment, "fish", "--no-config", "-c", script)
    assert status.success?, "#{errors}\n#{output}"
    assert_empty errors
    assert_includes output, "COLOR:D78A50"
    assert_includes output, "CHANGED:123456"
    assert_includes output, "RESTORED:ABCDEF"
  end

  def test_write_failure_rolls_back_generated_files
    FileUtils.mkdir_p("#{@home}/.config/kitty/kitty.conf")
    run_lacold("install", "kitty", success: false)
    refute File.exist?("#{@home}/state/state.json")
    assert_empty Dir.glob("#{@home}/state/themes/kitty/**/*.conf")
    assert_empty Dir.glob("#{@home}/.config/kitty/themes/**/*.conf")
  end

  def test_vim9_startup_uses_valid_comments_and_loads_selected_family
    startup = "#{@home}/.config/vim/vimrc"
    write(startup, "vim9script\nset background=light\n")
    run_lacold("install", "vim", "--color", "green", "--mode", "auto")
    assert_includes File.read(startup), "# >>> lacold vim >>>"
    script = "#{@home}/verify.vim"
    output = "#{@home}/vim-result"
    write(script, "vim9script\nwritefile([g:colors_name, &background], #{output.inspect})\nqa!\n")
    runtime = "#{@home}/.config/vim"
    _out, errors, status = Open3.capture3("vim", "-N", "--not-a-term", "-es", "--cmd", "set runtimepath^=#{runtime.gsub(' ', '\\ ')}", "-u", startup, "-S", script)
    assert status.success?, errors
    assert_equal ["lacold-air-green-ink", "light"], File.readlines(output, chomp: true)
  end

  def test_install_adopts_configured_color_and_mode
    path = "#{@home}/.codex/config.toml"
    write(path, "[tui]\ntheme = 'lacold-orange-light'\n")
    assert_includes run_lacold("list"), "air-orange-ink/light"
    assert_includes run_lacold("show", "codex"), "configured variant"
    run_lacold("install", "codex")
    assert_equal %w[air orange ink], state.fetch("items").fetch("codex").fetch("tuple")
    assert_equal "light", state.fetch("items").fetch("codex").fetch("mode")
  end

  def test_vim_gui_reload_preserves_statusline_colorscheme_hooks
    startup = "#{@home}/.config/vim/vimrc"
    write(startup, <<~VIM)
      vim9script
      set background=light
      def g:RestoreModeHighlights()
        highlight StatusModeNormal guifg=#FFFFFF guibg=#277FC1
        highlight StatusModeInsert guifg=#FFFFFF guibg=#417553
      enddef
      autocmd ColorScheme * g:RestoreModeHighlights()
    VIM
    run_lacold("install", "vim", "--color", "orange", "--mode", "auto")
    script, output = "#{@home}/events.vim", "#{@home}/event-result"
    write(script, <<~VIM)
      vim9script
      var events = ['GUIEnter']
      if exists('##OSAppearanceChanged')
        add(events, 'OSAppearanceChanged')
      endif
      var results: list<string> = []
      for appearance in ['light', 'dark']
        &background = appearance
        for event in events
          execute 'doautocmd ' .. event
          for group in ['StatusModeNormal', 'StatusModeInsert']
            add(results, synIDattr(hlID(group), 'bg', 'gui'))
          endfor
          add(results, g:colors_name)
          add(results, &background)
        endfor
      endfor
      writefile(results, #{output.inspect})
      qa!
    VIM
    runtime = "#{@home}/.config/vim"
    _out, errors, status = Open3.capture3("vim", "-N", "--not-a-term", "-es", "--cmd", "set runtimepath^=#{runtime.gsub(' ', '\\ ')}", "-u", startup, "-S", script)
    assert status.success?, errors
    results = File.readlines(output, chomp: true)
    results.each_slice(4) do |normal, insert, theme, mode|
      assert_equal "#277FC1", normal
      assert_equal "#417553", insert
      assert_equal "lacold-air-orange-ink", theme
      assert_includes %w[light dark], mode
    end
  end

  def test_codex_table_without_final_newline_is_updated
    path = "#{@home}/.codex/config.toml"
    write(path, "[tui]")
    run_lacold("install", "codex")
    assert_includes File.read(path), 'theme = "lacold-air-dark"'
  end

  def test_jsonc_changes_root_property_and_preserves_comments_and_nested_settings
    original = <<~JSONC
      {
        // personal preference
        "nested": {"theme": "keep", "url": "https://example.com"},
        "theme": {"mode": "system", "dark": "old"}, // keep this comment
      }
    JSONC
    updated = Lacold::JSONSettings.set(original, "theme", "Lacold Blue Dark")
    assert_includes updated, '"theme": "keep"'
    assert_includes updated, '"theme": "Lacold Blue Dark", // keep this comment'
    assert_includes updated, "// personal preference"
    inserted = Lacold::JSONSettings.set("{\"x\": [1, {\"a\": true} ] // comment\n}\n", "theme", "new")
    assert_includes inserted, '], // comment'
  end

  def test_managed_profiles_and_single_mode_overrides
    config = "#{@home}/profiles.json"
    write(config, JSON.generate(profiles: {compiler: {background: "sage", accent: "purple", syntax: "rainbow", mode: "auto"}}))
    run_lacold("install", "vim", "--preset", "paper")
    run_lacold("use", "vim", "--profile", "compiler", "--config", config)
    run_lacold("set", "vim", "syntax_parameter", "#123456", "--mode", "dark")
    base = "#{@home}/.vim/colors/lacold-sage-purple-rainbow"
    assert_includes File.read("#{base}.vim"), "#123456"
    assert_includes File.read("#{base}-dark.vim"), "#123456"
    refute_includes File.read("#{base}-light.vim"), "#123456"
    assert_includes run_lacold("show", "vim"), "profile compiler"
    run_lacold("reset", "vim", "syntax_parameter", "--mode", "dark")
    refute_includes File.read("#{base}.vim"), "#123456"
    run_lacold("use", "vim", "--background", "sage", "--accent", "purple", "--syntax", "ink", "--mode", "auto")
    assert_includes File.read("#{@home}/state/themes/vim/lacold.vim"), "lacold-sage-purple-ink"
    run_lacold("install", "kitty", "--preset", "pure", "--mode", "auto")
    run_lacold("set", "kitty", "accent_primary", "#123456")
    assert_includes run_lacold("show", "kitty"), '"accent_primary":"#123456"'
    %w[light dark].each { |mode| assert_includes File.read("#{@home}/.config/kitty/#{mode}-theme.auto.conf"), "cursor #123456" }
    run_lacold("reset", "kitty", "accent_primary")
    refute_includes File.read("#{@home}/.config/kitty/dark-theme.auto.conf"), "cursor #123456"
    run_lacold("use", "kitty", "pink", "auto")
    assert_equal %w[air pink ink], state["items"]["kitty"]["tuple"]
  end

  def test_v1_migration_rebuilds_once_and_keeps_real_air_names
    path = "#{@home}/.codex/config.toml"
    legacy = "[tui]\ntheme = \"lacold-rainbow-light\"\n"
    write(path, legacy)
    old = {"items" => {"codex" => {"color"=>"rainbow", "mode"=>"light", "overrides"=>{"light"=>{"syntax_keyword"=>"#123456"}}}},
           "files" => {path => {"item"=>"codex", "original"=>["# original\n"].pack("m0"), "mode"=>0o600, "sha256"=>Digest::SHA256.hexdigest(legacy)}}}
    write("#{@home}/state/state.json", JSON.generate(old))
    untouched = {
      "#{@home}/.config/kitty/themes/lacold-air-dark.conf" => "# Lacold Air Dark\n",
      "#{@home}/.config/kitty/themes/lacold-air-pink-ink-light.conf" => "# Lacold Air Pink Ink Light\n",
      "#{@home}/.config/kitty/themes/lacold-blue.notes" => "lacold-blue",
      "#{@home}/.config/zed/settings.json" => '{"theme": "Lacold Air Pink Ink Light"}',
      "#{@home}/.vimrc" => "colorscheme lacold-air-light\n"
    }
    untouched.each { |file, value| write(file, value) }
    snapshot = -> { Dir.glob("#{@home}/**/*", File::FNM_DOTMATCH).map { |file| [file, File.file?(file) && File.binread(file)] } }
    before = snapshot.call
    assert_includes run_lacold("migrate", "--dry-run"), "Would migrate"
    assert_equal before, snapshot.call
    write(path, legacy+"# edit")
    assert_includes run_lacold("migrate", success: false), "changed outside"
    write(path, legacy)
    run_lacold("migrate")
    assert_equal 2, state["schema_version"]
    assert_includes File.read(path), "lacold-air-blue-rainbow-light"
    assert_includes File.read("#{@home}/.codex/themes/lacold-air-blue-rainbow-light.tmTheme"), "#123456"
    assert_equal legacy, state["migrations"][path]["original"].unpack1("m0")
    after = snapshot.call
    run_lacold("migrate")
    assert_equal after, snapshot.call
    untouched.each { |file, value| assert_equal value, File.read(file) }
    run_lacold("remove", "codex")
    assert_equal "# original\n", File.read(path)
  end
end
