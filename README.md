# EXIF Toolkit

This mobile app can read, update and delete EXIF data of your images in your device.

## Features

* Biometric Authentication
* Read EXIF data from images
* Write EXIF data to images

## Getting Started

> Note: This app is currently available for devices with Android 13 or higher
* You can download the `APK` from the [Releases](https://github.com/Hetti219/EXIF_toolkit/releases/tag/v1.0.0) section of this repository or [click here.](https://github.com/Hetti219/EXIF_toolkit/releases/download/v1.0.0/exif-toolkit.apk)
* Install the `APK` and you're all set to use the app.

## Usage

* Open the app and click on _"Are you a new user? Sign up here"_ to create a user account. On successful account creation you will be redirected to the Login page.
* Enter your credentials and tap on Login to login to the app.

> Note: In both account creation you will be asked to give biometric authentication

* Tap on _"Select image to access EXIF data"_ button to select/capture an image.
* Read/update the data as necessary in the fields.
* Scroll down and tap _"Save modified EXIF"_ to save the modified data.

> Note: The images will be saved in `/storage/emulated/0/Android/media/io.github.hetti219/EXIF Toolkit` . If the modified image doesn't show up in the device gallery, check this path.

## Development

### Requirements

* Flutter `3.29.3` or newer (Dart `3.7.2` or newer)
* An Android device or emulator running Android 13 (API 33) or newer

### Firebase configuration

The app signs users in with Firebase Authentication. The configuration is not
part of the repository, so it has to be provided once for every machine that
builds the app. There are two ways to do that, pick one:

**1. `google-services.json` (the Android default)**

Create a Firebase project, enable the *Email/Password* sign in provider and
download the `google-services.json` of the app, then put it into
`android/app/google-services.json`. The Google Services Gradle plugin is
applied automatically as soon as that file exists, and the app picks the
configuration up at runtime.

**2. `--dart-define` values (works without any file in the repository)**

```sh
flutter run \
  --dart-define=FIREBASE_API_KEY=... \
  --dart-define=FIREBASE_APP_ID=... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=... \
  --dart-define=FIREBASE_AUTH_DOMAIN=... \
  --dart-define=FIREBASE_STORAGE_BUCKET=...
```

Without any of the two the app starts and explains that it has to be
configured instead of failing with a blank screen.

### Running the tests

```sh
flutter pub get
flutter analyze
flutter test
```

### Building a release APK

A release build is signed with the keystore in `android/key.properties`. The
file is not part of the repository, so create it once:

```sh
keytool -genkey -v -keystore ~/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload

cp android/key.properties.example android/key.properties
```

Then fill in `android/key.properties` with the path of the keystore and the
passwords. A release build without that file is stopped with an error instead
of being signed with the debug key, which everybody knows and which would
allow anyone to publish an update for this app.

```sh
flutter build apk --release
```

## License

This project is Licensed under GNU GENERAL PUBLIC LICENSE Version 3, 29 June 2007
