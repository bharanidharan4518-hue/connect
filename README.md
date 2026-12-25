# CONNECT

CONNECT helps small farmers connect directly with nearby buyers. Farmers can list
produce with prices, available quantities and pickup details; buyers can search
listings and send enquiries.

## Run the app

Install Flutter, then run these commands from `Source-Code/`:

```powershell
flutter pub get
flutter run
```

For static analysis and tests:

```powershell
flutter analyze
flutter test
```

To build a release APK:

```powershell
flutter build apk --release
```

The generated APK is at
`Source-Code/build/app/outputs/flutter-apk/app-release.apk`. The checked-in
`apk/CONNECT.apk` is a debug-signed build for direct installation, not a
production Play Store release.

## Web preview

Build the browser version with `flutter build web --release` from `Source-Code/`.
The generated static site is in `Source-Code/build/web`. For Vercel, use
`Source-Code` as the root directory, choose the Other framework preset, set the
build command to `echo Using checked-in Flutter web build`, and set the output
directory to `build/web`. The generated files are committed for static hosting;
rebuild and commit them again after changing the app.

## Data and account scope

Accounts, password hashes, profiles, listings, photos, enquiries and
notifications persist locally on each device. There is no cloud backend,
cross-device sync, push-notification service or account recovery. Farmers and
buyers on different devices cannot share listings or enquiries in this build.
Use a backend with server-side authorization and encrypted data storage before
deploying this as a multi-user production service.
