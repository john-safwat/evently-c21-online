# Evently

Flutter study project based on [Route C21, main](https://github.com/john-safwat/evently-c21-online/tree/62c21cae1930269e1574ebce6660ee4207b9177c). The changes in this package were prepared with AI assistance for review and hands-on practice. The introduction uses the original course category art.

## Run on Android

Use Flutter 3.50.3, a JDK 21 installation and an Android device or emulator.

```sh
flutter pub get
flutter gen-l10n
flutter test
flutter run
```

Choose Arabic or English and a light or dark theme, then go through the three introduction pages. The app remembers the preferences and skips the introduction on subsequent launches.

Use an authorized test account. Create a future event with a title of at least three characters and a description of at least ten characters. The pencil on your own card opens the editor in Home or Favorites. Saving only changes the editable fields. If the original event has been changed by another client, reopen it before saving again.

## Firebase

The Android and web clients still use the public Firebase configuration in the instructor’s project. Only use an approved test project and data. Enable Email/Password and Cloud Firestore in a project you control if the classroom project is unavailable. Run `flutterfire configure` to select that project. Firebase rules must enforce real access control on the server. This package does not deploy rules or change any backend.

Google login needs the provider enabled, the correct Android signing fingerprint and an OAuth client for this app. The classroom Android configuration does not include an OAuth client. Use an updated google-services.json or supply the matching web client ID with `--dart-define=GOOGLE_SERVER_CLIENT_ID=...` after configuring OAuth. Email login works independently of Google login when email authentication is enabled.

The included widget tests use injected callbacks for account and save operations. They do not create users, send email, or write to a live database.
