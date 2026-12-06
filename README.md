# Osama Gharib: marble contractor website

Flutter Web, Arabic (RTL). MVI on Cubit: each feature has `intent/`, `state/`, `event/`, `cubit/`, `pages` or `widgets`, plus `domain/` (entities, repository interfaces, use cases) and `data/` (repository implementations). `get_it` wires dependencies (`lib/app/di/injector.dart`).

Rules followed (from the owner's `codex_rule.md`): naming kept consistent, clean architecture, MVI per feature, validation/filtering/mapping only in use cases, functions up to 50 lines, files up to 300 lines, interfaces for repositories, a FEATURE.md per feature.

## Placeholders to fill (nothing was invented)
- WhatsApp, phone, address, map link: `lib/features/contact/data/repositories/contact_repository_impl.dart`
- England trip text: `lib/core/constants/placeholders.dart` (shown in the About section). The About text itself is written from the owner's own words.
- Prices: `lib/features/content/data/repositories/site_content_repository_impl.dart` (`prices`)

## Run and build
```
flutter pub get
flutter run -d chrome
flutter build web --release --base-href /<repo-name>/
```
Assets: videos in `assets/videos`, photos in `assets/images` (registered in `pubspec.yaml`). Fonts (Amiri, IBM Plex Sans Arabic, both OFL) are bundled in `assets/fonts`.

## Deployment
GitHub Actions builds the Flutter web release on every push to `main` and publishes `build/web` to `gh-pages`.
