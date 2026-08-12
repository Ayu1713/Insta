# Reel Insights — Setup Guide

Instagram-style **Your reels** player + **Reel insights** (Overview / Engagement / Audience) with a **hidden admin panel** for manual data editing. No Instagram API.

## Requirements

- Flutter SDK **3.12+** (project uses Dart `^3.12.0`)
- Android Studio / Android SDK (API 21+)
- A physical Android device or emulator

Verify Flutter:

```bash
flutter doctor
```

## Get the code running

```bash
cd Instagram-Clone   # or your project folder
flutter pub get
flutter run
```

Build a release APK:

```bash
flutter build apk --release
```

APK output path:

```
build/app/outputs/flutter-apk/app-release.apk
```

Install on a device:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## How to use (demo flow)

1. App opens on **Your reels** with a **bundled sample video playing** (looping).
2. Tap the **eye + `2.5K views`** at the bottom → opens **Reel insights**.
3. Switch tabs: **Overview**, **Engagement**, **Audience**. Charts and bars reflect the current dataset.
4. **Hidden admin**: long-press (~1.4s) anywhere on the reel screen or insights screen → **Admin Panel**.
5. In Admin, edit username, profile pic, video, thumbnail, all metrics, audience %, and chart CSV values → **Save**.
6. UI and charts refresh immediately. Data persists after app restart (local JSON on device).

**University tip:** Admin → Media → **Change reel video** to upload the clip you will show at your presentation (replaces the sample). Also change channel name / profile pic so the reel page matches your demo.

## Admin tips

- Chart fields use **comma-separated numbers** (e.g. `100, 85, 68, 55`).
- Date labels: `Jul 31, Aug 5, Aug 9`.
- **Reset to screenshot defaults** restores the seeded demo numbers.
- Status for impact rates: `Higher`, `Typical`, or `Lower`.

## Project structure

```
lib/
  main.dart
  core/                 # theme, formatters
  data/models/          # InsightData
  data/repositories/    # local JSON + media persistence
  state/                # InsightController (Provider)
  features/
    reel_player/        # Your reels UI
    insights/           # Overview / Engagement / Audience
    admin/              # Hidden admin panel
  widgets/
assets/
  images/               # default profile + thumbnail
  video/                # sample reel MP4
```

## Permissions (Android)

Declared in `android/app/src/main/AndroidManifest.xml`:

- `INTERNET` — Flutter / plugins
- `READ_MEDIA_IMAGES` / `READ_MEDIA_VIDEO` — gallery pick on Android 13+
- `READ_EXTERNAL_STORAGE` (maxSdk 32) — gallery pick on older Android
- Gallery intent `<queries>` for `GET_CONTENT` / `PICK` / `OPEN_DOCUMENT`
- Portrait lock: `android:screenOrientation="portrait"` + Flutter `setPreferredOrientations`
- App label: **Reel Insights**

On first gallery pick, Android may show a system permission / photo-picker sheet — that is expected.

## Notes for the client / university demo

- This is a **manual insights generator** — all numbers are editable locally.
- Boost / Edits promo buttons are visual only.
- PNG export is not included (take phone screenshots as agreed).
- Package: `com.innoforgetech.reel_insights`
