# Lacold for GNOME Terminal

Create a profile and load the downloaded .dconf file with dconf using the profile UUID.

Create a profile, find its UUID, then load the selected theme into that profile:

```sh
dconf load /org/gnome/terminal/legacy/profiles:/:PROFILE_UUID/ < lacold-air-dark.dconf
```
