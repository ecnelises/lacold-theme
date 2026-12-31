# Lacold

[Theme Composer](https://aozy.app/lacold/composer/) · [Gallery](https://aozy.app/lacold/composer/?view=gallery) · [Downloads](https://github.com/ecnelises/lacold-theme/releases/latest) · [Upgrading](#upgrading)

Lacold is an ink-first theme family for editors, terminals and developer tools.
Start with one of five Light/Dark pairs or compose your own. Native files work
without Ruby, a plugin service or a particular font.

| Preset | Background | Accent | Syntax |
| --- | --- | --- | --- |
| Pure | Air, grayscale | None | Pure |
| Air | Air | Blue | Ink |
| Paper | Paper | Pink (berry) | Ink |
| Sage | Sage | Green | Ink |
| Rainbow | Paper | Blue | Rainbow |

![Pure, Air, Paper, Sage and Rainbow. Light on the left, Dark on the right.](assets/screenshots/presets.png)

In Rainbow, `keepLowest` and `sort` are yellow-green. The methods `begin`, `end`
and `resize` use a cooler leaf green. Each preview uses IBM Plex Mono with italic
parameters and comments.
[Rainbow Light and Dark](assets/screenshots/rainbow.png) ·
[Paper Dark and Sage Dark](assets/screenshots/paper-sage-dark.png) ·
[Pure in grayscale](assets/screenshots/pure.png) ·
[Compare live](https://aozy.app/lacold/composer/?view=compare)

## Install

Download the VSIX for VS Code, or extract a target archive from
[Releases](https://github.com/ecnelises/lacold-theme/releases/latest).
[Composer](https://aozy.app/lacold/composer/) exports one appearance or a
pair for your target. Click a code line to select it in both panes. Pasted
text stays in the tab. Syntax scopes in the preview are approximate.

Editors: [VS Code](targets/vscode/README.md) ·
[Visual Studio](targets/visual-studio/README.md) ·
[Vim/NeoVim](targets/vim/README.md) · [Emacs](targets/emacs/README.md) ·
[IntelliJ](targets/intellij/README.md) · [Zed](targets/zed/README.md) ·
[Xcode](targets/xcode/README.md) · [CotEditor](targets/coteditor/README.md) ·
[Kate](targets/kate/README.md) · [Gedit](targets/gedit/README.md) ·
[DrRacket](targets/dr-racket/README.md)

Terminals: [Terminal.app](targets/terminal-app/README.md) ·
[iTerm2](targets/iterm2/README.md) ·
[GNOME Terminal](targets/gnome-terminal/README.md) ·
[Windows Terminal](targets/windows-terminal/README.md) ·
[Konsole](targets/konsole/README.md) · [Kitty](targets/kitty/README.md)

CLI tools: [Fish](targets/fish/README.md) · [Tmux](targets/tmux/README.md) ·
[Zellij](targets/zellij/README.md) · [bat](targets/bat/README.md) ·
[fzf](targets/fzf/README.md) · [Nano](targets/nano/README.md) ·
[BTop](targets/btop/README.md) · [Codex CLI](targets/codex/README.md) ·
[OpenCode](targets/opencode/README.md) · [Agy](targets/agy/README.md)

Fish, Vim/Neovim, OpenCode and iTerm2 combine complete pairs into adaptive
files. Kitty includes three automatic appearance files. Other targets
provide individual appearances or integration snippets. Agy inherits its
terminal. Use the filename in your download when an example uses a different
preset. Terminals can reuse an equivalent family when only syntax differs.

## Compose from the command line

Use Ruby 3.2 or later. The generator uses only the standard library.

```sh
bin/lacold list
bin/lacold build
bin/lacold build --preset paper --mode dark
bin/lacold build --preset pure --target vscode,emacs,vim
bin/lacold build --background sage --accent purple --syntax rainbow \
  --mode light --target vscode,emacs,vim --output tmp/custom
bin/lacold build --preset paper --accent green
bin/lacold build --profile compiler --config profiles.json
```

With no selection, `build` generates ten variants in `dist/`. Mode and target
filters accept comma lists. A custom selection starts with Air, Blue and Ink.
Choosing only a background also chooses its usual accent. A preset or profile
supplies a base, then explicit options win. Omit mode or use `auto` for a pair.
`--all` enumerates 108 combinations in 54 pairs and only accepts mode, target
and output filters. Give each build its own output directory to keep it.
Subsequent builds remove obsolete, unmodified files from the earlier manifest.

Save this as `profiles.json`, or download it from Composer. The generator
reads a file only when you select a named profile.

```json
{"profiles":{"compiler":{"background":"sage","accent":"purple","syntax":"rainbow","mode":"auto"}}}
```

- **Background** chooses air, paper or sage. Light and Dark have separate palettes.
- **Accent** chooses none, blue, green, orange, pink or purple. None keeps
  controls neutral. Functional colors and Rainbow syntax remain available.
- **Syntax** chooses pure, ink or rainbow. Pure uses weight and luminance.
  Ink emphasizes keywords, types and macros. Rainbow separates keywords,
  types, functions, parameters, strings, numbers and macros into seven hues.
  Method calls use a second shade of green when the language distinguishes
  them. Ordinary names, properties and namespaces keep the foreground color.

Only Air + None + Pure makes all Lacold roles grayscale, including ANSI,
diffs and diagnostics. Other Pure syntax combinations keep the paper and UI
colors. Host defaults, third-party decorations, explicit terminal RGB escapes
and local overrides can add color. Parameter italics and bold definitions
depend on the scopes a host exposes and on your font. Generic calls stay upright.

### How editors color calls

In `std::sort(scores.begin(), scores.end())`, Rainbow colors the free function
`sort` yellow-green and the member calls `begin` and `end` leaf green.
Function and method declarations and definitions use yellow-green.

| Editor or format | What the theme can distinguish |
| --- | --- |
| VS Code | Semantic functions, methods and their declaration or definition modifiers. C++ TextMate also separates member calls. |
| bat and Codex CLI | TextMate scopes supplied by the grammar. Some grammars group every call together. |
| Neovim | Tree-sitter call and definition captures, plus LSP types and modifiers. Classic Vim has a shared Function group. |
| Emacs | Separate method faces in lsp-mode and tree-sitter.el. Native Font Lock and Eglot may share a function face. |
| IntelliJ Platform | Default function and method keys, plus Java method declaration and call attributes. |
| Zed | Language query captures. Rust exposes method calls, while the C++ query can group them with free functions. |
| Visual Studio | C++ function, function template and member function classifications, plus managed method names. |
| Xcode, Kate, Gedit, CotEditor and OpenCode | A shared function or command style stays green in Rainbow. |
| DrRacket | Scheme symbols share one foreground color. |

A language that reports every method with one classification uses leaf
green for both calls and definitions. Callable objects such as
`std::ranges::sort` can arrive as variables. The theme respects that
classification. Composer illustrates typical cases without a language server.

## Upgrading

| Previous selection | Current selection | Family ID |
| --- | --- | --- |
| Air Blue or Blue | Air | `lacold-air` |
| Air Green or Green | `--color green` | `lacold-air-green-ink` |
| Air Orange or Orange | `--color orange` | `lacold-air-orange-ink` |
| Air Pink or Pink | `--color pink` | `lacold-air-pink-ink` |
| Air Purple or Purple | `--color purple` | `lacold-air-purple-ink` |
| Old Rainbow | `--color rainbow` | `lacold-air-blue-rainbow` |
| New Rainbow | `--preset rainbow` | `lacold-rainbow` |

Append `-light` or `-dark` for a single appearance. Legacy Rainbow keeps Air
with the upgraded syntax palette. Rebuild old custom accents or export them
from Composer. In VS Code, reselect the theme after upgrading the extension.
Reimport app-managed profiles and update startup references manually when
the host keeps its own database.

Run `lacold migrate --dry-run` before `lacold migrate`. Managed installations
retain overrides and original backups. The migration recognizes specific
historical filenames and references in known directories. New Air is valid.
Without versioned state, a bare Rainbow name is ambiguous and stays untouched.
Use `lacold use ITEM rainbow auto` for legacy Rainbow after adoption.
Migration backups live in the private state file separately from removal.

## Shell command

`lacold` is a sourceable shell function, with entry points for
[Fish](lacold.fish), [Bash](lacold.bash), and [Zsh](lacold.zsh). Keep this checkout
available and source the matching file from your shell configuration
(Ruby 3.2+ is required):

```fish
# ~/.config/fish/config.fish
source "/path/to/lacold-theme/lacold.fish"
```

```sh
# ~/.bashrc
source "/path/to/lacold-theme/lacold.bash"

# ~/.zshrc
source "/path/to/lacold-theme/lacold.zsh"
```

The functions reuse the Ruby generator in this checkout; no new executable,
package installation, or daemon is needed. The existing `bin/lacold` remains
the developer build command.

```sh
lacold list                              # all 27 targets, files, configured colors
lacold show kitty                        # palette roles, hex values, references
lacold variants
lacold install kitty --preset paper --mode auto
lacold install vim --profile compiler --config profiles.json
lacold use vim --background sage --accent purple --syntax ink --mode auto
lacold install fish --color orange --mode auto
lacold install fzf --color orange --mode auto
lacold use kitty pink auto
lacold set kitty bg '#202124' --mode dark
lacold set all accent_primary '#88AACC'   # all managed items, both appearances
lacold set vim syntax_keyword '#B09BDD'
lacold reset kitty bg
lacold reload all
lacold remove kitty
lacold migrate --dry-run
lacold migrate                           # upgrade known names and managed items
```

`install` writes native files and configures selection for Fish, Kitty, Vim,
Emacs, Codex, fzf, bat, Tmux, Nano, BTop, Zellij, Zed, OpenCode and VS Code.
For an existing recognizable Lacold selection, installation keeps its color
and mode unless you specify options. `install all` includes every target;
targets requiring application-specific import have their artifacts and native
instructions staged in the local theme library. Xcode, CotEditor, Gedit, Kate
and Konsole receive theme files but still require selection in the app.
System permissions can prevent writes to an application's theme directory.

`use`, `set`, `reset`, `reload`, and `remove` operate on managed items. First
run `install ITEM` to adopt an existing installation. `all` for these commands
means all managed items. `list` also reports unmanaged installations and reads
recognizable selections from explicitly named config files. It cannot inspect
the live selection inside every running GUI app. For unmanaged items, `show`
labels generated palette previews separately from installed file references.

Color overrides stay local and regenerate both explicit Light/Dark files and
adaptive family files. `show` lists role names such as `bg`, `fg`,
`accent_primary`, `semantic_red`, and `syntax_keyword`. Quote hex colors so
shells do not interpret `#` as a comment. These functions do not write overrides
back into the repository's authored palettes.

Fish, fzf, and bat update in the invoking shell; bat's theme cache is rebuilt
when available. Fish appearance notifications update fzf and bat automatically.
Fish, Kitty, Vim, iTerm2, and OpenCode have native adaptive artifacts. Other apps
need their usual reload/restart or import, as reported by `list`. In Bash/Zsh,
set `LACOLD_APPEARANCE=light` or `dark` before `lacold reload all` to choose the
fallback for targets without native adaptive support; the default is dark.

State, generated files, and original-file backups live under
`${XDG_STATE_HOME:-~/.local/state}/lacold/`; set `LACOLD_STATE_HOME` to override
this location. XDG config/data directories, `CODEX_HOME`, and `BAT_CONFIG_DIR`
are respected. State/backups are private files. A failed multi-item operation
restores file contents; removal restores originals and leaves files with
external edits untouched by aborting before changes. If a managed file was
edited outside Lacold, reconcile it with the original backup before retrying.
Empty directories can remain after removal.

## Development

```sh
bundle install
bundle exec rake check
bundle exec rake build
bin/lacold build --all --output tmp/all
bundle exec rake site
node test/preview_test.mjs
python3 scripts/check_site.py
python3 -m http.server 8000 --bind 127.0.0.1 --directory _site
```

Open [localhost](http://127.0.0.1:8000/). The static site uses Ruby-generated
palette data and fetches only the selected target index and requested download.
Aozy publishes it under `/lacold/composer/`. To refresh the four README
specimens, run `python3 scripts/screenshots.py` with Chrome, Playwright and
IBM Plex Mono available while serving the site locally.

Tests use Bash, Zsh, Fish and Vim in disposable homes. The validator checks
catalog coverage, pairing, contrast and extension references. Text colors
are moved toward black or white in 1% steps where needed, particularly for
secondary type colors on light paper. Muted comments and decorative guides
are assessed separately. Manifest schema 2 records tuples, checksums and
per-target file aliases. Release tags build archives and a VSIX with vsce.
Marketplace and Open VSX publishing require their repository credentials.

## License

[MIT](LICENSE)
