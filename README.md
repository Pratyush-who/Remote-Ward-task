# FeedbackHub

A local-first Flutter app for collecting user feedback: sign in, capture who is reporting, describe the bug, attach screenshots/videos, and store everything on-device with Hive. Owners can browse history and export all feedback to CSV behind biometric/device authentication.

No Firebase, no cloud, no backend. All data stays on the device.

## Features

- **Static authentication** – hardcoded credentials live in `AuthBloc` (`test@gmail.com` / `test@123`). The session persists in Hive; logout clears it. The Google button is visual only.
- **Five-screen submission flow** – User Details → Bug Description → Media Collection → Submit → Thank You. Going Back never loses input; the draft lives in `FeedbackFlowCubit`.
- **Media** – multi-image and video picking; files are copied to the app documents directory (`feedback_media/`), only paths go into Hive. Preview, remove, and graceful handling of missing files.
- **Device info** – manufacturer, model, OS, OS version and app version are attached to every submission.
- **History** – list of submissions with reference ID, name, summary, date and media count; detail view with media previews. Updates live via a Hive watch stream.
- **CSV export** – requires `local_auth` (fingerprint/face, falling back to device PIN/pattern/password). Saves to `Downloads/FeedbackHub` through MediaStore (scoped storage) on Android, with a share action.
- **No duplicates** – each flow gets a UUID up front; it becomes the feedback ID and `add` is idempotent. "Submit another" resets only the in-memory draft.

## Getting started

```powershell
flutter pub get
flutter run
flutter analyze
flutter test
```

Requires Flutter 3.44+ / Dart 3.12+. Android `minSdk` is Flutter's default (24+; needed by `local_auth`).
Biometric export needs a device or emulator with a screen lock set.

## Architecture

Feature-first Clean Architecture with BLoC.

```
lib/
  core/            di/ (get_it), router/, theme/, constants/, utils/, widgets/
  services/        database/ (Hive init + boxes), storage/ (media, export), device/ (device info, biometrics)
  features/
    authentication/   data/ domain/ presentation/ (AuthBloc, LoginPage)
    user_details/     UserDetailsBloc + page
    bug_description/  BugDescriptionBloc + page
    media_collection/ MediaCollectionBloc, page, preview
    thank_you/        success screen
    feedback_history/ entities, Hive adapters, repositories (interface + impl), HistoryBloc, pages
    feedback_flow/    FeedbackFlowCubit – in-memory submission draft
    export/           CsvService, ExportBloc, page
  main.dart
```

Rules of the road:

- Widgets only dispatch events and render state; validation and business logic live in BLoCs / `core/utils/validators.dart`.
- Hive is touched only inside `DatabaseService` and repository implementations. BLoCs depend on repository **interfaces**.
- `get_it` wires services, repositories, and app-wide state (`AuthBloc`, `FeedbackFlowCubit`). Screen-level BLoCs are created by their pages.
- Hive `TypeAdapter`s are hand-written (index-keyed fields, no code generation): `UserDetails` (typeId 1), `Feedback` (typeId 2).
- If the database cannot open, the app shows a retry screen instead of crashing.

## Packages

`flutter_bloc`, `equatable`, `get_it`, `hive`, `hive_flutter`, `path_provider`, `path`, `uuid`, `image_picker`, `video_player`, `device_info_plus`, `package_info_plus`, `local_auth`, `media_store_plus`, `share_plus`. Dev: `bloc_test`, `mocktail`.

## Testing

`flutter test` covers: auth, user-details, bug-description, media-collection and export BLoCs; Hive repositories including persistence across reopen; CSV escaping/format; validators; and a login → user-details widget flow.

## Design

Light Material 3 theme with a restrained indigo accent on warm neutrals, ink-black primary actions, subtle borders, tight tracking on headings, 12–16 px radii, and short fade/slide entrances. Tokens live in `core/theme` and `core/constants`.

## Known limitations

- Light theme only (no dark mode).
- Video thumbnails are placeholders (no frame extraction); video preview uses `video_player` and is unavailable on desktop targets without a backend.
- Media copied for an abandoned (never submitted) draft stays in the app media folder until removed in-app.
