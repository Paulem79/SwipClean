<div align="center">

# 🧹 SwipClean

**Clean up your photo library by swiping.**
Right to keep, left to delete. Month by month, until your phone can breathe again.

[![Latest release](https://img.shields.io/github/v/release/Paulem79/SwipClean?color=7B5CFF&label=download)](https://github.com/Paulem79/SwipClean/releases/latest)
![Android 11+](https://img.shields.io/badge/Android-11%2B-2ED3A0?logo=android&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)
![No internet permission](https://img.shields.io/badge/internet%20permission-none-FF7A59)
[![MIT license](https://img.shields.io/badge/license-MIT-lightgrey)](LICENSE)

<img src="docs/images/demo.gif" width="280" alt="Swiping photos right to keep them and left to delete them">

</div>

## ✨ Features

- **Swipe or tap** to keep or delete, with undo and share.
- **Organized by month**, plus *Recents* and *On this day*. Finished months get crossed out.
- **Photos and videos**: tap a video to play it before deciding.
- **One last look** before anything moves: tap a photo to save it.
- **Safe by design**: deleted files go to Android's trash for 30 days. Restore them, or erase them to free the space right away.
- **Stats and streak** 🔥: see how much you have cleared and keep the habit going.
- **Fast**: the whole library is listed with a single query, even with thousands of photos.
- **English and French**, following your system language (English otherwise).

## 📸 Screenshots

| Months | Swipe | Last look |
|:---:|:---:|:---:|
| <img src="docs/images/home.png" width="250" alt="Home screen listing months"> | <img src="docs/images/swipe.png" width="250" alt="Swiping a photo to keep it"> | <img src="docs/images/review.png" width="250" alt="Reviewing photos before deleting them"> |

| Done! | Trash | En français |
|:---:|:---:|:---:|
| <img src="docs/images/success.png" width="250" alt="Success screen"> | <img src="docs/images/trash.png" width="250" alt="Trash with restore and erase"> | <img src="docs/images/home_fr.png" width="250" alt="Home screen in French"> |

<sub>The pictures shown are generated illustrations, not real photos.</sub>

## 📥 Install

1. Open the [latest release](https://github.com/Paulem79/SwipClean/releases/latest).
2. Download the APK for your phone:

   | File | For |
   |---|---|
   | `SwipClean-…-arm64-v8a.apk` | **Most phones** (pick this one) |
   | `SwipClean-…-armeabi-v7a.apk` | Older 32-bit phones |
   | `SwipClean-…-x86_64.apk` | Emulators and x86 devices |
   | `SwipClean-…-universal.apk` | Not sure? Works everywhere, but larger |

3. Open the file and allow installing from this source if Android asks.
4. On first launch, allow access to **all** photos and videos.

Requires Android 11 or newer.

## 🔒 Privacy

SwipClean does not request the internet permission, so your photos cannot leave your phone through the app. There is no account, no ads and no tracking. Sorting decisions are stored locally.

> [!WARNING]
> **Erase** in the app's trash is permanent. With nothing selected it erases everything listed there, which may include files trashed by other apps.

## 🛠️ Build from source

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) and the Android SDK.

```bash
git clone https://github.com/Paulem79/SwipClean.git
cd SwipClean
flutter pub get
flutter test
flutter build apk --release --split-per-abi
```

To sign with your own key, create `android/key.properties` (ignored by git). Without it, the build uses the debug key.

```properties
storeFile=/path/to/your.jks
storePassword=...
keyAlias=...
keyPassword=...
```

## 🧭 Project layout

```
lib/
  logic.dart           date grouping, streak, formatting (pure and tested)
  library.dart         media library and sorting decisions
  media_channel.dart   bridge to the native code
  screens/             home, swipe, review, success, trash
  l10n/                English and French strings
android/.../MainActivity.kt   MediaStore: listing, trash, restore, delete
```

To add a language, copy `lib/l10n/app_en.arb` to `app_<code>.arb` and translate it.

## 📄 License

[MIT](LICENSE)
