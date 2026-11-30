# KOMPAK

KOMPAK is a Flutter-based Android application designed to help children communicate their needs through visual categories, picture-based items, and audio playback.

The application provides a simple interface for children to select everyday needs, while parents or caregivers can manage the categories, items, images, and audio content.

## Features

### Child Communication Interface
- Browse predefined categories for everyday activities.
- Select items within each category.
- Display item images or emoji representations.
- Play audio associated with an item.
- Display the phrase "Aku mau [item name]" on the item detail screen.
- Play phrase audio when available.

### Category Management
- Add, edit, and delete categories.
- Choose an icon for each category.
- Select a photo for a category.
- Crop selected category photos before saving.

### Item Management
- Add, edit, and delete communication items.
- Assign items to categories.
- Set item names and emoji representations.
- Select custom images for items.
- Attach audio files for item names and phrases.
- Record audio directly through the application.
- Browse suggested items for supported categories.

### Parent Area and Settings
- Access the parent area using a four-digit PIN.
- Change the parent PIN.
- Manage categories and items.
- Enable or disable guide audio playback.

### Local Data Storage
- Store category and item data in SQLite.
- Store application preferences using SharedPreferences.
- Retain category and item image and audio file paths.
- Use soft deletion for communication items through the `is_deleted` field.

## Default Categories

The application initializes the following categories:

| Category | Description |
|---|---|
| Makan | Food and meals |
| Minum | Drinks |
| Mandi | Bathing and personal hygiene |
| Toilet | Bathroom needs |
| Bermain | Play activities |
| Belanja | Shopping |
| Sakit | Health-related needs |
| Belajar | Learning activities |

Initial items are provided for supported categories. Additional items can be managed through the parent area.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Application framework |
| Dart | Programming language |
| SQLite (`sqflite`) | Local relational database |
| SharedPreferences | Local application preferences |
| audioplayers | Audio playback |
| record | Audio recording |
| image_picker | Image selection |
| image_cropper | Image cropping |
| file_picker | Selecting audio files |
| path_provider | Accessing application directories |
| path | File path utilities |
| Material 3 | Application UI foundation |

The application uses custom Nunito and Baloo2 font assets.

## Project Structure

```text
kompak/
├── android/
│   └── app/
│       ├── build.gradle.kts
│       └── src/
│           └── main/
│               └── AndroidManifest.xml
├── assets/
│   ├── fonts/
│   │   ├── Nunito-Regular.ttf
│   │   ├── Nunito-Bold.ttf
│   │   └── Baloo2-Bold.ttf
│   └── icon/
│       └── kompak_icon.jpeg
├── lib/
│   ├── database/
│   │   └── app_database.dart
│   └── main.dart
├── analysis_options.yaml
├── pubspec.yaml
└── README.md
```

## Requirements

The project configuration specifies:

- Flutter SDK with Dart SDK constraint `^3.13.5`.
- Android SDK with compile SDK 36.
- Java 17 for Android compilation.

A compatible Flutter installation and Android development environment are required.

## Installation

Clone the repository:

```bash
git clone https://github.com/Sabilangit/Kompak.git
cd Kompak
```

Install dependencies:

```bash
flutter pub get
```

## Run the Application

Connect an Android device or start an Android emulator.

Check available devices:

```bash
flutter devices
```

Run the application:

```bash
flutter run
```

## Build APK

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK is located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

**Build configuration note:** The current Android Gradle configuration uses the debug signing configuration for the release build. A production signing configuration should be set up before distributing the application through an app store.

## Database

The application uses SQLite through `sqflite`.

Database file name:

```text
teman_bicara.db
```

Current database version: `4`.

### Database Tables

**categories**

| Column | Type |
|---|---|
| id | INTEGER PRIMARY KEY |
| name | TEXT |
| icon | TEXT |
| color | INTEGER |

**items**

| Column | Type |
|---|---|
| id | INTEGER PRIMARY KEY |
| category_id | INTEGER |
| name | TEXT |
| emoji | TEXT |
| image_path | TEXT |
| audio_path | TEXT |
| phrase_audio_path | TEXT |
| is_deleted | INTEGER |

The `items.category_id` field references `categories.id` with cascading deletion. Foreign key enforcement is enabled.

Database upgrades preserve existing item data when adding the `is_deleted` column for older database versions.

## Android Permissions

The Android manifest declares the following permission:

- `RECORD_AUDIO` — required for recording item audio.

The manifest also registers the UCrop activity used for image cropping.

## Development

The main application entry point is:

```text
lib/main.dart
```

Database operations are implemented in:

```text
lib/database/app_database.dart
```

Dependency and application asset configuration is maintained in:

```text
pubspec.yaml
```

## Developer

Developed by **Sabil Ahmad** as a commissioned project based on client requirements.

## Project Status

**Completed and delivered to the client.**

The application development has been completed based on the agreed client requirements, and the project has been handed over to the client.

This repository is retained as the project's source code and development reference.

Build verification, automated test results, and production release status are not documented here.
