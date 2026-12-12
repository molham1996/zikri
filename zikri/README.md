# Zikri (ذِكري)

A simple Arabic dhikr counter app built with Flutter.

## Features

- Independent counter for each dhikr.
- Add, edit, and delete dhikr entries.
- Set an optional target for each dhikr.
- Reset an individual counter after confirmation.
- Save dhikr entries and counter values locally on the device.
- Arabic right-to-left interface.
- Dark visual theme with emerald and gold accents.

## Tech Stack

- Flutter
- Dart
- Material 3
- `shared_preferences` for local persistence

## Run Locally

1. Install Flutter and configure the Flutter SDK.
2. Clone this repository.
3. From the project directory, run:

   ```bash
   flutter pub get
   flutter run
   ```

## Project Structure

```text
lib/
  main.dart
  models/
    dhikr.dart
  screens/
    home_screen.dart
  services/
    dhikr_storage.dart
```

## Notes

- Dhikr data is stored locally on the device.
- No backend service or user account is configured in this project.
- Platform build files and generated caches are excluded from version control where appropriate.

## Screenshots

Add app screenshots here before publishing the repository.
