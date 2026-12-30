# Lacold for Vim and NeoVim

Copy a scheme from `colors/` (or the downloaded `.vim` file) to
`~/.vim/colors/` or `~/.config/nvim/colors/`. Use its basename with
`:colorscheme`.

Complete families follow `background` automatically. Try `:colorscheme lacold-air`.
Neovim Tree-sitter and LSP parameter captures use italics. Classic Vim
syntax files can link their parameter group to `LacoldParameter`.

Custom statuslines should take their normal-mode accent from the current
theme instead of fixing it to blue. Lacold's `Cursor` background follows
`accent_primary`, including local color overrides:

```vim
let tint = synIDattr(synIDtrans(hlID('Cursor')), 'bg', 'gui')
let tint_cterm = synIDattr(synIDtrans(hlID('Cursor')), 'bg', 'cterm')
```

Apply those colors in your `ColorScheme` callback so changing the family or
appearance updates the statusline too. Insert, Visual, and Replace indicators
can retain distinct semantic colors; they need not all use the tint.
