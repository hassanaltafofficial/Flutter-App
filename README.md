# Hassan's Learning

A Flutter learning community demo. The home screen displays a course catalog
using `GridView.count` and a collection of `Product` objects. Open **Community
contacts** for the contact list built with `ListView.builder`, **Students** for
responsive student cards, or use **Register** to open the learner-registration
form. Selecting a student opens a profile with a `SliverAppBar`; student data
is passed through `Navigator.push`, and the detail screen returns with
`Navigator.pop`. The app also demonstrates a navigation drawer, bottom
navigation bar, bottom app bar with a floating action button, cards, and
orientation-aware layouts. Registration validates contact and education
details, radio selections, password confirmation, and optional memberships.
Registration is a local UI demo; it does not transmit or persist personal data.
The Students screen fetches user profiles from JSONPlaceholder over HTTP,
decodes them into the `Student` model, and shows loading, error, and retry
states. The model also supports JSON serialization and deserialization.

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
