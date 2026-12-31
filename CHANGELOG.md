# Changelog

## 0.3.2

- Rainbow brings green back to method calls. In `std::sort(scores.begin(), scores.end())`, `sort` stays yellow-green while `begin` and `end` use a cooler leaf green. Editors with one shared function style keep a single green.
- [Preview Rainbow](https://aozy.app/lacold/composer/?b=rainbow) in Light and Dark. Update the VS Code extension or reimport your theme to see the change.

## 0.3.1

- Rainbow keeps definitions and free calls such as `std::sort` green. Member calls such as `scores.begin()` use the foreground when the language distinguishes them. The seven colors and italic parameters are unchanged.
- Aligned semantic tokens, grammar scopes and editor-specific styles. Some languages share a single style for all calls or all methods.
- Updated the [Composer](https://aozy.app/lacold/composer/?b=rainbow) preview, downloads and screenshots with a C++ example. Reimport your theme or update the VS Code extension to see the changes.

## 0.3.0

- Choose Pure, Air, Paper, Sage or Rainbow in Light and Dark across 27 targets.
- [Compose a theme](https://aozy.app/lacold/composer/), compare two palettes and export a native file, package or reusable JSON profile.
- Use italic parameters where language scopes allow them. Pure adds typographic hierarchy and grayscale diagnostics, diffs and ANSI colors.
- Manage local installations and overrides from Fish, Bash and Zsh.
- **Upgrade** — Blue becomes Air. The Rainbow preset now uses Paper. Use `--color rainbow` for Air with the new spectrum. Review the [migration guide](https://github.com/ecnelises/lacold-theme/blob/master/README.md#upgrading) before switching.

## 0.2.0

- Rename theme variants from `Lacold Air <Color>` to `Lacold <Color>` (`lacold-<color>-<mode>`).
- Add Lacold Rainbow Light and Dark variants.
- Refactor Fish themes to native adaptive `.theme` format with Light/Dark appearance support.
- Strengthen Codex CLI, CotEditor, and Visual Studio theme generation.

## 0.1.0

- Add the Air background collection with five monochrome accents and Light/Dark modes.
- Add the static palette catalog, generator CLI, validation, and deterministic manifest.
- Add all 27 adapters covering the 28 named carriers (Vim and NeoVim share one compatible output).
- Cover core Emacs UI and editing faces plus Org, Magit, Corfu, Company, and Vertico.
- Add the interactive GitHub Pages specimen and release automation.
