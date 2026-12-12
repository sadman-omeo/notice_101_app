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
- Persistent read status using local storage
- Pull to refresh
- Skeleton loading, empty and error states
- Light and dark themes
- Debug options for simulated API failures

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

Riverpod manages notice data and asynchronous operations. Temporary UI states, such as the selected filter and expanded notice, are managed locally.

Dio interceptors simulate API responses without requiring an external server. Fetch requests have a five-second delay to demonstrate skeleton loading, while save requests have a 500-millisecond delay.

Read statuses are stored using Shared Preferences so they can persist across application restarts.

Optimistic updates provide immediate visual feedback. If a save operation fails, the previous notice state is restored and the user receives a Retry option.

The five original notices from the assessment brief were retained, with seven additional fictional notices added to complete the dataset.

## Debug Options

The menu in the application provides options to simulate the next loading or saving failure.

These failures are deterministic rather than random.

## Limitations and Future Improvements

- Category filters, swipe actions and attachment chips were not prioritized.
- Additional widget and integration tests would improve test coverage.
- Network detection currently checks connectivity rather than actual internet reachability.
- Further testing across devices and screen sizes is needed.
- Physical Android device testing was blocked by a Gradle JVM crash in the development environment.

## AI Usage

AI assistance was used for implementation guidance, code drafting, debugging, architecture planning and documentation.

The development prompts are recorded in `AI_USAGE.md`.

## Developer

Sadman Ahmed Omeo



# AI Usage Log

## Project: Notice 101

**AI Tool:** ChatGPT

AI assistance was used for development planning, implementation guidance, code drafting, troubleshooting. The following entries summarize the prompts used throughout the development process.

## Development Prompts

1. Guide me through creating a Flutter project in Android Studio.

2. Help resolve the Flutter SDK upgrade error on Windows.

3. Help resolve Android Studio project creation and plugin compatibility issues.

4. Suggest the required dependencies and a suitable feature-based folder structure according to the assessment requirements.

5. Help prepare 12 bilingual mock notices using the provided starter data.

6. Help resolve Material UI dependency and import warnings.

7. Guide the implementation of a simple Freezed notice model with JSON serialization.

8. Help implement a mock API with local storage and persistent read status.

9. Guide the repository implementation and Riverpod state management with simple logic.

10. Help configure application themes, English and Bangla localization, and GoRouter.

11. Suggest implementations for skeleton loading, empty states, error handling, optimistic updates and rollback.

12. Help resolve the MaterialLocalizations error during language switching.

13. Help integrate Dio mock requests, connectivity detection and bulk read-status persistence.

14. Help troubleshoot the Gradle daemon crash encountered while running the application on a physical Android device.

15. Explain how to restore the original Gradle configuration.

16. Guide the final testing, Git commits and project documentation.

## Scope of AI Assistance

AI assistance contributed to implementation guidance, code drafting, technical explanations and debugging. The implementation approach prioritized simple logic, readable code and compliance with the assessment requirements.

## Limitations

Physical Android device testing encountered a Gradle JVM crash. Although fixed later and tested in phone (SM E225F)

The prompts listed above are chronological summaries rather than a verbatim conversation transcript.
