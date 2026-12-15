# AI Usage Log — Prompts One by One

Below is the chronological record of AI prompts used to build, review, and refine this project.

---

### Prompt 1
> Set up NoticeBoard project structure and dependencies with Clean / Feature-based architecture (`features/notices/{data,domain,presentation}`), domain models, Dio mock adapter, and Riverpod state management.

**Outcome:** Created initial feature folder structure, `Notice` and `NoticeCategory` models, `DioMockAdapter`, `NoticeLocalService`, `NoticeRepository`, and presentation screens/widgets.

---

### Prompt 2
> Fix `flutter analyze` issues and widget test setup.

**Outcome:** Resolved static analysis warnings, updated Material 3 `CardThemeData`, and added unit and widget smoke tests.

---

### Prompt 3
> Integrate Assessment Brief specifications: optimistic updates, rollback, double-tap protection, 12 notices dataset, swipe actions, and theme palette (`#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`).

**Outcome:** Added optimistic mark-as-read / mark-all-read, rollback SnackBar, swipe-to-read/unread with undo, bilingual notices, and the brief color palette.

---

### Prompt 4
> Check the whole project and check the PDF (`Assessment Brief 10 ms.pdf`), check everything matching in this project.

**Outcome:** Audited every file against the brief and identified mismatches: missing `@freezed` and `@riverpod` codegen usage, missing `easy_localization` JSON assets, hardcoded user text and raw error strings, Dart-hardcoded mock data instead of a local JSON file, unformatted files, debug fail switch not wired to `loadNotices()`, cache swallowing load errors, swipe Undo blocked during the 5-second delay, and unread override persistence across restarts.

---

### Prompt 5
> Fix all the issues and match the full project as per the PDF requirements.

**Outcome:**
- Added `easy_localization` (`assets/translations/en.json`, `assets/translations/bn.json`) and removed all hard-coded user text.
- Moved the 12 bilingual mock notices into `assets/mock/notices.json` loaded by `DioMockAdapter` with a 5-second simulated delay.
- Migrated `Notice`, `NoticeFilterState`, and `RollbackEvent` to `@freezed` (+ `json_serializable`) and all providers/notifiers to `@riverpod` / `@Riverpod` codegen via `build_runner`.
- Centralized all colors and spacing in `AppTheme` (`AppSpacing` and `AppSemanticColors` `ThemeExtension`s) for light and dark mode.
- Fixed Error State reachability (wired single-shot debug fail switch into `NoticeList` fetch/refresh, removed silent cache swallowing, removed raw error display), added double-tap guard to `markAllAsRead`, fixed Swipe Undo during in-flight requests, preserved expanded notices in the Unread filter, and upgraded local storage to explicit read/pin override maps.
- Updated unit/widget tests, `README.md`, and formatted all Dart files.
