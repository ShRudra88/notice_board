# Notice 101 — Student Notice Board

A calm, clear, and scannable single-screen notice board built with Flutter (Dart 3). Students see campus notices, unread items stand out without relying on color alone, tapping a notice expands it in place and marks it read optimistically, and failed saves roll back kindly with a Retry snackbar.

---

## Design Direction & Palette

- **Primary**: `#0891B2`
- **Light Container / Unread Tint**: `#E6F6FA`
- **Dark Surface / Ink**: `#0F2530`
- **Error / Highlight**: `#E5484D`
- **Themes**: Light and dark themes defined in `lib/core/theme/app_theme.dart` with `AppSpacing` and `AppSemanticColors` `ThemeExtension`s.

---

## How to Run

1. **Prerequisites**: Latest stable Flutter SDK with Dart 3.
2. **Install dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run code generation** (`freezed`, `json_serializable`, `riverpod_generator`):
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
4. **Verify static analysis, formatting, and tests**:
   ```bash
   dart format --output=none --set-exit-if-changed lib test
   flutter analyze
   flutter test
   ```
5. **Run the app**:
   ```bash
   flutter run
   ```

---

## Architecture & Tech Stack

- **State Management**: `flutter_riverpod` + `riverpod_annotation` / `riverpod_generator` codegen
- **Models**: `freezed` + `json_serializable`
- **Routing**: `go_router`
- **Networking / Mock API**: `dio` + `DioMockAdapter` backed by local JSON (`assets/mock/notices.json`) with a 5-second simulated delay
- **Localization**: `easy_localization` (`assets/translations/en.json` and `assets/translations/bn.json`) with zero hard-coded user text
- **Persistence**: `shared_preferences` storing explicit read/unread and pin overrides so state survives app restarts

```text
assets/
├── mock/notices.json                 # 12 bilingual mock notices
└── translations/
    ├── en.json                       # English UI strings
    └── bn.json                       # Bangla UI strings
lib/
├── core/
│   ├── localization/locale_formatter.dart
│   └── theme/app_theme.dart          # Light/dark ThemeData, AppSpacing, AppSemanticColors
└── features/notices/
    ├── data/                         # DioMockAdapter, NoticeLocalService, NoticeRepositoryImpl, Riverpod data providers
    ├── domain/                       # Freezed Notice & NoticeFilterState, NoticeCategory, NoticeRepository interface
    └── presentation/                 # Riverpod codegen providers, NoticeListScreen, NoticeCard, NoticeFilterChips, NoticeSearchBar
```

> **Layer Boundary**: Screens and widgets in `presentation/` never import `data/`.

---

## Testing States (Loading, Empty, Error, Rollback)

- **Loading State**: `DioMockAdapter.simulatedDelay` is set to **5 seconds** so skeleton placeholders are clearly visible on initial load and pull-to-refresh.
- **Empty State**:
  - **Unread empty**: Mark all notices read and select the `Unread` chip to see *"You're all caught up"*.
  - **Empty inbox**: Comment out the `'notices'` line in `lib/features/notices/data/dio_mock_adapter.dart` (return `[]`) to verify the *"No notices yet"* empty view.
- **Error State & Rollback**:
  - Tap the **bug icon** in the search bar to arm the single-shot debug failure switch.
  - **Pull to refresh** -> triggers the Error State (*"Couldn't load notices"*) with a working **Retry** button (no raw errors).
  - **Tap an unread notice** or **Mark all read** -> optimistically updates, fails once, rolls back to unread, and displays a SnackBar with **RETRY**.

---

## Key Decisions

1. **In-place expansion with Unread filter retention**: Tapping a notice expands it via `AnimatedCrossFade` and marks it read immediately. When viewing the `Unread` filter, currently expanded notices stay visible until collapsed so the student can finish reading without the card disappearing mid-tap.
2. **Override-map persistence (`Map<String, bool>`)**: Storing explicit read/unread overrides (instead of only a set of read IDs) ensures marking an initially-read notice as unread also survives app restarts and stays synced with `DioMockAdapter`.
3. **Versioned double-tap protection with Undo support**: Duplicate taps of the same action are ignored while in-flight, while tapping **Undo** on a swipe SnackBar immediately supersedes the pending operation with a newer version token.
4. **Theme extensions for colors & spacing**: `AppSpacing` and `AppSemanticColors` keep all colors and spacing centralized in the theme across light and dark modes.

---

## What Was Cut

- **Real backend / authentication**: Replaced by `DioMockAdapter` serving `assets/mock/notices.json` as required by the brief (mock data only, no API keys).
- **Attachment PDF viewer**: Tapping an attachment chip shows a localized download confirmation SnackBar instead of opening an embedded PDF renderer.

---

## What I Would Do With More Time

1. **Push Notifications (FCM)**: Real-time alerts for emergency and exam notices with deep-link expansion.
2. **Real File Preview / Download**: Open PDF attachments with native viewers or `url_launcher`.
3. **Golden / Integration Tests**: Add golden screenshot tests for light/dark modes and both English/Bangla locales.

---

## AI Usage Log

All AI prompts used during development are logged one by one in [AI_PROMPTS.md](AI_PROMPTS.md).
