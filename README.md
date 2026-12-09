# Hassan's Learning

A responsive Flutter learner-registration app. The form collects contact and
education details, validates the institution and radio selections, checks
password confirmation, and allows either no memberships or all three optional
memberships. Registration is a local UI demo; it does not transmit or persist
personal data.

## Run and test

Install the [Flutter SDK](https://docs.flutter.dev/get-started/install), then
from this folder run:

```powershell
flutter pub get
flutter devices
flutter run -d <device-id>
```

For Android, enable Developer options and USB debugging on your phone, connect
it by USB, and select its ID from `flutter devices`. To create and install a
debug APK:

```powershell
flutter build apk --debug
adb install -r build\app\outputs\flutter-apk\app-debug.apk
```

For iPhone or iPad, use a Mac with Xcode installed, connect and trust the
device, then run `flutter run -d <device-id>`. iOS builds and installation
require macOS and Xcode; they cannot be performed from Windows.

Run the widget tests and analyzer with:

```powershell
flutter test
flutter analyze
```
