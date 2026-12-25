# apk/

The CONNECT release APK is generated here. Do not edit the APK by hand.

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item ..\Source-Code\build\app\outputs\flutter-apk\app-release.apk .\CONNECT.apk
```

Install on a connected phone with `adb install -r .\CONNECT.apk`, or with
`flutter install` from `Source-Code/`.

Release builds currently use the Flutter debug signing config. Configure a production
keystore before publishing to a store.
