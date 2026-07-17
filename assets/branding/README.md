# Branding assets

These three PNGs are the SINGLE point of branding for the whole app. Replace
them and re-run the two regen commands below to swap the brand:

- `logo.png`          — full mark (icon + wordmark), transparent BG.
                        Used by `AppLogo(variant: full)` everywhere — login
                        header, onboarding, empty states, etc.
- `logo_mark.png`     — icon-only mark, transparent BG.
                        Used by `AppLogo(variant: mark)` — app bars,
                        compact spaces.
- `launcher_icon.png` — 1024×1024 PNG used by `flutter_launcher_icons` and
                        `flutter_native_splash` for the Android / iOS
                        launcher icon and the native splash screen.

The current files were generated from the master at `ui-ux/app/logo.png` by
running:

```bash
cd Mobile-app
dart run tool/build_branding.dart
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

To swap the logo later, replace `ui-ux/app/logo.png` (or directly overwrite
the three files in this folder) and re-run the same three commands.
