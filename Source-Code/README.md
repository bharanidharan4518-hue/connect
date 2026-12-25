# CONNECT

CONNECT connects small farmers directly with nearby buyers. Farmers publish produce
with photos, prices, remaining quantities and pickup directions; buyers search local
listings and send enquiries directly to growers.

## Run

```powershell
flutter pub get
flutter run -d chrome --web-port=8080
flutter run
```

## Verify and build

```powershell
flutter analyze
flutter test
flutter build apk --release
```

The Android package ID is `com.connect.connect_app`. The release APK is generated at
`build/app/outputs/flutter-apk/app-release.apk`.

## Data and account scope

Accounts, password hashes, profiles, listings, photos, enquiries and in-app
notifications persist locally on the device. Passwords are hashed with PBKDF2-SHA256.
There is no cloud backend, cross-device synchronisation, push-notification service or
account recovery in this build. A backend with server-side authorization and encrypted
data storage is required before deploying this app as a multi-user production service.
Do not use a shared device for private account information.
