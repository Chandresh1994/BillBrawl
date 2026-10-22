# BillBrawl Flutter Starter (Android)

A playful, offline-first colour-based bill-splitting game built with Flutter.

## Included
- Five modes: Equal Split, Random Split, Roulette, Number Spin, Tap Battle
- 2–12 colour players
- Offline gameplay
- Persistent local history using `shared_preferences`
- Bright Material 3 interface

## Important
This repository contains Flutter source files and build instructions. It is not a compiled APK. The source has not been compiled or device-tested in this environment, so run `flutter analyze` and test before release.

## Windows setup
1. Install [Git for Windows](https://git-scm.com/download/win).
2. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install/windows).
3. Install [Android Studio](https://developer.android.com/studio).
4. In Android Studio's SDK Manager, install the Android SDK Platform, Build-Tools, Platform-Tools, and Command-line Tools.
5. Open PowerShell and run:

```powershell
flutter doctor
flutter doctor --android-licenses
```

Accept the Android SDK licences and resolve any remaining `flutter doctor` issues.

## Create the Android project
From a parent folder, run:

```powershell
flutter create --platforms=android billbrawl
```

Copy this repository's `lib\main.dart` into `billbrawl\lib\main.dart` and this repository's `pubspec.yaml` into `billbrawl\pubspec.yaml`, replacing the generated files. Then run:

```powershell
cd billbrawl
flutter pub get
flutter analyze
flutter run
```

Connect an Android phone using USB, enable Developer options and USB debugging, then accept the debugging prompt. Alternatively, create an emulator in Android Studio's Device Manager.

## Build a release APK
From the project folder:

```powershell
flutter build apk --release
```

APK output:

`build\app\outputs\flutter-apk\app-release.apk`

Copy it to your phone and install it. You may need to allow installation from that file manager. Only install APKs you built or trust.

## Test checklist
- Change the bill amount.
- Select 2, 4, and 12 players.
- Confirm equal and random split totals add up exactly.
- Spin roulette and number mode multiple times.
- Confirm Tap Battle counts taps only after Start.
- Close/reopen the app and confirm history persists.
- Test on different Android screen sizes.

## Current limitations
- Sound and vibration controls are UI preferences only; native sound/haptics are not implemented yet.
- Share Result is not implemented yet.
- Equal/random split results are saved to history when generated.
- Tap Battle is a shared-device, two-player mode; ties are resolved randomly.
