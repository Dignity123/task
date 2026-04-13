# Task Manager (Flutter + Firestore)

A Flutter task list with **real-time cloud sync** via Firebase Cloud Firestore. The home screen is a `StatefulWidget` that combines local UI state (search text, expanded rows, text fields) with a `StreamBuilder` fed by a dedicated service layer.

## Features

- **Add tasks** with validation (empty titles are blocked with a snackbar).
- **Live list** from Firestore using `.snapshots()` — no manual refresh.
- **Mark tasks complete** with a checkbox; updates persist with `updateTask`.
- **Delete tasks** with a confirmation dialog and optional **swipe-to-delete** (also confirms).
- **Nested subtasks** stored as an array field on each task document; expand a task to add, toggle, or remove subtasks.

## Project layout

| Path | Role |
|------|------|
| `lib/main.dart` | Firebase init, Firestore cache settings, `MaterialApp` |
| `lib/models/task.dart` | `Task` + `Subtask` with `toMap`, `fromMap`, `copyWith` |
| `lib/services/task_service.dart` | `addTask`, `updateTask`, `deleteTask`, `streamTasks` |
| `lib/screens/task_list_screen.dart` | UI, `StreamBuilder`, validation, dialogs |

## Firebase setup

1. Create a Firebase project and enable **Cloud Firestore** (test rules are fine for class demos).
2. Run **FlutterFire** from the project root: `flutterfire configure` (generates `lib/firebase_options.dart` and platform config).
3. Ensure Android has `google-services.json` under `android/app/` (FlutterFire usually places it).

Firestore collection: **`tasks`**. Documents contain:

- `title` (string)
- `isCompleted` (bool)
- `createdAt` (timestamp)
- `subtasks` (array of maps: `id`, `title`, `isCompleted`)

## Run

```bash
flutter pub get
flutter run
```

## Build APK

```bash
flutter build apk
```

Output: `build/app/outputs/flutter-apk/app-release.apk`.

## Enhanced features (stretch)

These go beyond the minimum CRUD bar and are implemented in code:

1. **System theme (light / dark)** — `MaterialApp` uses `themeMode: ThemeMode.system` with matching light and dark `ColorScheme` themes so the app follows the device setting.
2. **Firestore local persistence** — After `Firebase.initializeApp`, the app sets `FirebaseFirestore.instance.settings` with `persistenceEnabled: true` and unlimited cache size so recently loaded tasks remain available when the network is flaky (platform-dependent; mobile SDKs support this pattern).
3. **Real-time search** — A search field filters the visible list by task title without extra Firestore reads (client-side filter on the streamed list).
4. **Swipe-to-delete** — `Dismissible` on each task triggers the same confirmation flow as the delete button.


