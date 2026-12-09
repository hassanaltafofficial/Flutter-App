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

## Local storage lab

Open **Storage** in the bottom navigation to compare four storage approaches:

- **RAM**: a counter that resets when the screen/app is recreated.
- **SharedPreferences**: saves a small name setting on the device.
- **SQLite (`sqflite`)**: stores, lists, and deletes structured tasks on Android
  and iOS. The demo displays a platform note on web and desktop.
- **Hive**: stores local NoSQL notes and updates the list when the box changes.

These are local demonstrations; data is not uploaded to a server. Shared
preferences and Hive keep their values on the device, while the RAM counter is
temporary.

### Implementation evidence

These Chrome captures show the storage demonstrations in this app. SQLite is
restricted to Android and iOS, so the web build reports that platform limitation.

![RAM and SharedPreferences storage options](docs/screenshots/storage-api-evidence.png)

![SQLite and Hive storage options](docs/screenshots/storage-api-evidence-details.png)

## Firebase / Cloud Firestore

The Android app is registered with the `hassan-s-learning` Firebase project.
Firebase Core and Cloud Firestore are dependencies, and Firebase initializes
when the app runs on Android. `lib/firebase_options.dart` and
`android/app/google-services.json` are generated configuration; rerun
`flutterfire configure --project=hassan-s-learning --platforms=android` if the
registered platforms or Firebase project change.

The Cloud Firestore database still needs to be created:

1. Enable the [Cloud Firestore API for this project](https://console.developers.google.com/apis/api/firestore.googleapis.com/overview?project=hassan-s-learning).
2. In the [Firebase Console](https://console.firebase.google.com/project/hassan-s-learning/firestore),
   create a Cloud Firestore database in **production mode**. Choose a location
   close to the app's users; the location cannot be changed after creation.
3. From the project root, deploy the checked-in deny-by-default rules:

   ```powershell
   firebase deploy --only firestore:rules --project=hassan-s-learning
   ```

These rules intentionally block all reads and writes until authentication and
the app's data-access requirements are designed. Do not replace them with
public read/write rules or store user passwords in Firestore.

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
