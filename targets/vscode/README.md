# Lacold for Visual Studio Code

Use **Extensions → Install from VSIX…** and select the downloaded VSIX. Then
open **Preferences → Color Theme** and select the Lacold theme.

```sh
code --install-extension <downloaded-file>.vsix
```

The release extension includes five Light/Dark pairs. Composer downloads use
a separate extension ID per family. A single-mode download replaces that
family's pair if you install it over the same extension. Avoid installing the
same preset through multiple extensions.

Enable semantic highlighting for italic parameters and distinct definitions.
Languages without semantic tokens use the grammar's TextMate scopes.
