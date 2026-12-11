# EXIF Toolkit

This mobile app can read, update and delete EXIF data of your images in your device.

## Features

* Read EXIF data from images
* Write EXIF data to images

## Getting Started

> Note: This app is currently available for devices with Android 13 or higher
* You can download the `APK` from the [Releases](https://github.com/Hetti219/EXIF_toolkit/releases/tag/v1.0.0) section of this repository or [click here.](https://github.com/Hetti219/EXIF_toolkit/releases/download/v1.0.0/exif-toolkit.apk)
* Install the `APK` and you're all set to use the app.

## Usage

The app has no account and needs no sign in, it opens the editor right away.

* Tap on _"Select image to access EXIF data"_ button to select/capture an image.
* Read/update the data as necessary in the fields.
* Scroll down and tap _"Save modified EXIF"_ to save the modified data.

> Note: The images will be saved in `/storage/emulated/0/Android/media/io.github.hetti219/EXIF Toolkit` . If the modified image doesn't show up in the device gallery, check this path.

## Development

### Requirements

* Flutter `3.29.3` or newer (Dart `3.7.2` or newer)
* An Android device or emulator running Android 13 (API 33) or newer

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
