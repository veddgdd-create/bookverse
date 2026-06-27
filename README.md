# BookVerse

BookVerse is a production-oriented Flutter books library app built with Clean Architecture, Riverpod, GetIt, Dio, Hive, GoRouter, Material 3, Firebase Authentication integration, and Google Books API.

## Features

- Splash screen with animated logo.
- Onboarding with illustrated pages.
- Email login, registration, forgot password, and Google Sign-In entry point.
- Firebase Auth support with a safe demo fallback when Firebase is not configured.
- Home screen with trending, popular, new release, best-rated, category, and recommendation sections.
- Real-time search, recent searches, and suggestions.
- Categories with infinite pagination.
- Book details with hero cover animation, metadata, favorite, save offline, share, preview, and read online actions.
- Favorites and offline library stored locally with Hive.
- Theme switching, profile settings, and analytics-ready structure.
- Offline-first cache and connectivity-aware error handling.
- Secure-storage abstraction for auth/session data, ready to swap to a platform vault in hardened production builds.

## Architecture

```text
lib/src
  core
    constants
    di
    errors
    network
    router
    services
    storage
    theme
  features
    auth
      data
      domain
      presentation
    books
      data
      domain
      presentation
    onboarding
    splash
```

## Setup

1. Install Flutter stable 3.38 or newer.
2. Run `flutter pub get`.
3. Run `flutter run -d chrome`, `flutter run -d windows`, or an Android/iOS device.

## Firebase

The app compiles and launches without Firebase project files. Until Firebase is configured, authentication uses a local demo user so development is not blocked.

For production Firebase Auth:

1. Create a Firebase project.
2. Enable Email/Password and Google providers.
3. Install FlutterFire CLI.
4. Run `flutterfire configure` from the project root.
5. Replace the defensive initialization in `lib/src/core/di/service_locator.dart` with:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

6. Import the generated `firebase_options.dart`.

## API

BookVerse uses the free Google Books API:

```text
https://www.googleapis.com/books/v1/volumes?q=flutter
```

No API key is required for basic usage. For higher quota production traffic, add a Google API key through environment configuration and inject it in `ApiClient`.

## Verification

Run:

```bash
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```
