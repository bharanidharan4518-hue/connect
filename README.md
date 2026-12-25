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

## Data and account scope

Accounts, password hashes, profiles, listings, photos, enquiries and
notifications persist locally on each device. There is no cloud backend,
cross-device sync, push-notification service or account recovery. Farmers and
buyers on different devices cannot share listings or enquiries in this build.
Use a backend with server-side authorization and encrypted data storage before
deploying this as a multi-user production service.
