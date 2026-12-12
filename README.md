# Osama Gharib: marble contractor website

Flutter Web, Arabic (RTL). Features use Clean Architecture and MVI/Cubit. `get_it` wires dependencies in `lib/app/di/injector.dart`.

## API configuration

All API calls go through the shared `WebServices` abstraction and one injected `http.Client`. The project base URL is centralized in `lib/core/network/api_config.dart`; feature repositories provide only their Supabase Function path.

For local development, copy `.env.json.example` to `.env.json` and set the project URL. `.env.json` is ignored by Git.

```bash
flutter pub get
flutter run -d chrome --dart-define-from-file=.env.json
flutter build web --release --base-href /Osama/ --dart-define-from-file=.env.json
```

You can override the value directly with `--dart-define=API_BASE_URL=https://your-project.supabase.co`. Flutter Web configuration is public in the generated client bundle; never place secrets or service-role keys there.

## Assets and deployment

Assets are in `assets/images`, `assets/images/webp`, and `assets/videos`. GitHub Actions deploys the Flutter Web build from `main` to `gh-pages`. Set the repository variable `API_BASE_URL` to override the default project URL in deployment.
