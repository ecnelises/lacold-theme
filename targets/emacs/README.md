# Lacold for Emacs

Copy the selected `-theme.el` files into a directory on
`custom-theme-load-path`. Load the scheme using the filename without
`-theme.el`.

```elisp
(load-theme 'lacold-paper-dark t)
```

Parameter italics depend on the major mode or semantic token provider.
Generic variable faces remain upright. Remove stale compiled copies after
renaming a theme.
