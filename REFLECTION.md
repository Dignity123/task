# Reflection: Task Manager + Firestore

## 1) Objective + Expectation

**Objective:** Build a `StatefulWidget` task list backed by Firestore streams so the UI reflects cloud data immediately, with full CRUD and nested subtasks.

**Expectation:** I expected that calling `setState()` would be the main driver for *all* list updates. I also assumed wiring Firestore would be mostly configuration, with fewer moving parts in Dart than actually appear once streams, validation, and nested data are involved.

## 2) What You Obtained

**Result:** Full success for the required flow on a configured Firebase project: tasks appear after `flutter run`, survive app restart, update live on checkbox toggles and subtask edits, and delete correctly with confirmation. Unit tests pass for model serialization.

**Partial / environment-dependent:** Offline persistence and swipe UX depend on platform SDK behavior; search is client-side only (appropriate for small lists, not thousands of documents).

## 3) Evidence

- **Analyzer:** `flutter analyze` reports no issues.
- **Tests:** `flutter test` passes (`test/task_model_test.dart`).
- **Build:** `flutter build apk` produces `build/app/outputs/flutter-apk/app-release.apk`.
- **Runtime:** Adding a task creates a document in the `tasks` collection; toggling completion updates `isCompleted`; expanding a task shows `subtasks` array updates in the console.

*(Replace this sentence with your own screenshot or screen recording reference if submitting for a course: e.g. Firestore console showing `tasks` documents after adding “Buy milk”.)*

## 4) Analysis

**StatefulWidget vs StreamBuilder:** Most list refreshes come from `StreamBuilder` listening to `.snapshots()`, not from `setState()`. `setState()` is still required for UI-only state: search query filtering, which rows are expanded, and clearing text controllers after a successful add. The learning point is *separating* “cloud-driven rebuilds” (stream) from “local interaction state” (`setState`).

**Model contract:** Centralizing `toMap` / `fromMap` on `Task` and `Subtask` avoids subtle key mismatches when updating nested `subtasks`. `copyWith` made toggle logic readable without mutating objects in place.

**Service layer:** Keeping Firestore calls in `TaskService` keeps widgets thinner and makes it easier to change collection names or add pagination later.

**Subtask UI:** Each expanded panel uses its own `TextEditingController` (via `_SubtaskPanel`) so multiple expanded tasks do not share one field accidentally.

**UX:** Empty, loading, and error paths are explicit in `StreamBuilder`. Delete uses a dialog; swipe uses `confirmDismiss` so deletes are never silent.

## 5) Improvement Plan

**Next change:** Add **pagination** or `limit` + `startAfter` on the `tasks` query and a “load more” control. **Why:** Firestore charges per read; a single growing collection becomes slow and costly at scale. Pagination is the first structural change I would make before adding indexes for compound queries or moving subtasks to subcollections.

---

## Critical thinking prompts (brief)

1. **Easiest objective:** The `Task` model with `toMap` / `fromMap` — it is deterministic and easy to verify with unit tests.

2. **Hardest objective:** Coordinating **nested updates** (subtasks) with Firestore `update` while keeping the UI responsive — the misconception was wanting to patch one subtask field in isolation; Firestore updates work best when the document shape is clear and the model stays the single source of truth for writes.

3. **Expected vs obtained:** Expecting `setState` to refresh cloud data — **obtained** behavior is stream-driven refresh; debugging would use `print`/`debugPrint` on stream errors, Flutter DevTools for rebuilds, and the Firestore console to verify writes.

4. **Commit history story:** A clean history would show: Firebase deps → model → service → UI stream → subtasks → UX polish → enhanced features → README/APK. *(Adapt to your actual commits.)*

5. **Thousands of tasks:** Pagination first, then composite indexes if sorting/filtering in-query, then possibly subcollections for subtasks if document size grows large.

---

## Objective alignment (summary)

| Objective | Evidence |
|-----------|----------|
| StatefulWidget | `TaskListScreen` holds controllers + expansion state |
| Firestore integration | `TaskService`, `firebase_options`, init in `main.dart` |
| Full CRUD | add / stream / update (toggle + subtasks) / delete |
| StreamBuilder | Live list in `task_list_screen.dart` |
| Validation + UX | Snackbars, spinner, empty copy, error text, delete confirm |
