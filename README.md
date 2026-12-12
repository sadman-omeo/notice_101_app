# Notice 101

A bilingual student notice board application developed using Flutter for the 10 Minute School Flutter Developer assessment.

## Features

- English and Bangla language support
- 12 bilingual mock notices
- All and Unread filters
- Dynamic unread count
- Expandable notice cards
- Mark as read and mark all as read
- Optimistic updates with rollback
- Retry action for failed requests
- Persistent read and unread status using local storage
- Pull to refresh
- Skeleton loading, empty and error states
- Light and dark themes
- Debug options for simulated API failures

## Bonus Features

- Category filters for Classes, Exams and General notices
- Swipe right to mark a notice as read
- Swipe left to mark a notice as unread
- Undo option for swipe actions
- Clickable PDF attachment chips

## Technology Stack

- Flutter and Dart
- Material UI
- Riverpod and Riverpod Annotation
- GoRouter
- Dio
- Freezed
- JSON Serializable
- Easy Localization
- Shared Preferences
- Connectivity Plus

## How to Run

Install the dependencies:

```bash
flutter pub get
```

Generate the required model and provider files:

```bash
dart run build_runner build
```

Run the application:

```bash
flutter run
```

## Project Structure

```text
lib/
├── core/
│   ├── router/
│   ├── theme/
│   └── notice_provider.dart
├── features/
│   └── notices/
│       ├── data/
│       ├── domain/
│       └── presentation/
└── main.dart

assets/
├── data/
└── translations/
```

## Key Design Decisions

The application follows a feature-based architecture that separates the presentation, domain and data layers.

Riverpod manages notice data and asynchronous operations. Temporary UI states, such as the selected filter, selected category and expanded notice, are managed locally.

Dio interceptors simulate API responses without requiring an external server. Fetch requests have a five-second delay to demonstrate skeleton loading, while save requests have a 500-millisecond delay.

Read and unread statuses are stored using Shared Preferences so they can persist across application restarts.

Optimistic updates provide immediate visual feedback. If a save operation fails, the previous notice state is restored and the user receives a Retry option.

Category filters work alongside the All and Unread filters. The unread count represents the total unread notices across all categories.

A separate reusable widget handles swipe gestures. Users can mark notices as read or unread through swiping and restore the previous status using the Undo option.

The five original notices from the assessment brief were retained, with seven additional fictional notices added to complete the dataset. Mock PDF attachment links were added to selected notices.

## Debug Options

The menu in the application provides options to simulate the next loading or saving failure.

These failures are deterministic rather than random.

## Limitations and Future Improvements

- PDF attachment chips are clickable, but actual document viewing and downloading are not implemented.
- Additional widget and integration tests would improve test coverage.
- Network detection currently checks connectivity rather than actual internet reachability.
- Further testing across devices and screen sizes is needed.
- Offline caching and real backend integration could be introduced in the future.
- Gradle JVM and Kotlin compilation issues were encountered during development and addressed through build configuration adjustments.

## AI Usage

AI assistance was used for implementation guidance, code drafting, debugging, architecture planning and documentation.

The AI usage log, including individual summaries of the development prompts in chronological order, is available in [AI_USAGE.md](./AI_USAGE.md).



## Developer

Sadman Ahmed Omeo


