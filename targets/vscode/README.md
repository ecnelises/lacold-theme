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

## Rainbow calls

In `std::sort(scores.begin(), scores.end())`, look for a green `sort` and
foreground-colored `begin` and `end`. Function and method declarations keep
the definition style when the language marks them as declarations or
definitions. A provider that only reports `method` uses the foreground for
both. A callable object such as `std::ranges::sort` may be a variable.

To check a particular name, place the caret on it and run **Developer:
Inspect Editor Tokens and Scopes**. Compare the semantic token type and
modifiers with the TextMate scope. IntelliSense may refine the color after
the document opens.
