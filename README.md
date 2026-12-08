# NoticeBoard - Student Notice Board Application

NoticeBoard is a calm, scannable, and offline-capable notice board application designed for students. It displays real-time campus announcements, class schedule changes, exam reminders, and emergency notices with in-place expansion, optimistic read tracking, bilingual support (English & Bangla), and friendly error rollback handling.

---

## 🎨 Color Palette & Design Direction

- **Primary Accent**: `#0891B2` (Cyan 600)
- **Light Container Background**: `#E6F6FA`
- **Dark Surface / Text**: `#0F2530`
- **Error & Highlight Accent**: `#E5484D`

---

## 🚀 How to Run

1. **Prerequisites**: Ensure Flutter SDK (v3.0.0+) is installed.
2. **Fetch Dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run Static Analysis & Unit Tests**:
   ```bash
   flutter analyze
   flutter test
   ```
4. **Launch Application**:
   ```bash
   flutter run
   ```

---

## 🏗️ Architecture & Project Structure

The project follows a strict **Clean / Feature-Based Architecture**:

```
lib/
├── core/
│   └── localization/       # AppStrings & English/Bangla language state notifier
└── features/
    └── notices/
        ├── domain/         # Domain Entities (Notice, NoticeCategory, NoticeFilterState)
        ├── data/           # Data Access (DioMockAdapter, NoticeRepository, NoticeLocalService)
        └── presentation/   # Presentation Layer (NoticeListScreen, NoticeCard, Filter Chips, Riverpod Providers)
```

> **Strict Architectural Boundary Rule**: Screens and widgets in `presentation/` **NEVER** import the `data/` layer directly. They interact exclusively with Riverpod providers (`noticeListProvider`, `filterStateProvider`) and domain entities (`Notice`).

---

## ⚡ Key Technical & Design Choices

1. **In-Place Notice Expansion**: Tapping a notice card expands it smoothly in place (`AnimatedCrossFade`) to reveal full text, author, and downloadable attachments without navigating away.
2. **Optimistic Updates & Graceful Rollback**:
   - Marking a notice as read (on tap or swipe) updates the UI immediately.
   - **Double-Tap Protection**: In-flight HTTP operations guard against rapid multiple taps (`_inProgressOperations`).
   - **Rollback on Error**: If the mock API save fails (simulated via the Single-Shot Bug Switch in the search bar), the UI rolls back to unread state and presents a SnackBar with a `Retry` action button.
3. **Bilingual Support (EN / BN)**: Zero hardcoded text in screens or widgets. All UI labels and mock notice content seamlessly switch between English and Bangla.
4. **Local Persistence**: Read status, pinned notices, and offline JSON caches survive app restarts via `SharedPreferences`.

---

## 📊 States Implementation Summary

- **Loading State**: Displays clean skeleton placeholder cards during API fetch (1.2s delay enabled).
- **Empty State**: Displays friendly empty views ("You're all caught up" / "আপনি সব নোটিশ পড়ে ফেলেছেন!") when no unread notices or filter matches exist.
- **Error State**: Shows a friendly error view with a `Retry` button on network failure.

---

## ✂️ What Was Cut & Trade-Offs

- **Complex Backend Authorization**: Auth tokens were omitted in favor of local student session state.
- **Heavy Media Streaming**: Attachment files are represented as downloadable PDF metadata rather than full document renderers.

---

## 🔮 What I Would Do With More Time

1. **Firebase Cloud Messaging (FCM)**: Real-time push notifications for urgent/emergency notices.
2. **SQLite / Drift Local Database**: Full offline relational querying for large archive histories.
3. **CalDav / iCal Integration**: Add exam dates and class schedule changes directly to device calendars.

---

## 🤖 AI Usage Log

| Prompt # | User Prompt | AI Action / Result |
| :--- | :--- | :--- |
| **Prompt 1** | *"Set up NoticeBoard project structure and dependencies."* | Generated domain models (`Notice`, `NoticeCategory`), Dio mock adapter, and Riverpod state management setup. |
| **Prompt 2** | *"Fix flutter analyze issues and Widget test setup."* | Fixed method signature overrides, card theme data formatting, and test assertions. |
| **Prompt 3** | *"Integrate Assessment Brief specifications: optimistic updates, rollback, double-tap protection, 12 notices dataset, and theme palette."* | Updated UI palette (`#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`), added double-tap protection, optimistic rollback, swipe-to-read, and full bilingual support. |
