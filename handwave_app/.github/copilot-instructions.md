# Copilot Instructions for handwave_app

## Project Overview
- **handwave_app** is a Flutter application for real-time sign language translation, with camera-based gesture recognition and educational features.
- The app is structured using Provider for state management, with clear separation of concerns: screens, models, services, viewmodels, and widgets.

## Architecture & Key Components
- **State Management:** Uses `provider` for theming (`ThemeManager`), display settings (`DisplayManager`), and user flows (e.g., `SignUpViewModel`).
- **Screens:** Main navigation is via `MainScreen`, which switches between `HomeScreen`, `CameraScreen`, `LearnScreen`, `ProfileScreen`, and pushes `DictionaryScreen`.
- **Camera & ML:** `CameraScreen` streams frames to a WebSocket server for hand detection and sign prediction. ML models (e.g., TFLite) are stored in `assets/`.
- **User Auth:** Social login is handled in `AuthService` (Google, Facebook), with user profiles in `models/user_profile.dart`.
- **Dictionary & Learning:** `DictionaryScreen` displays static sign entries; `LearnScreen` embeds YouTube videos and feedback forms.
- **Display Customization:** `DisplayManager` manages text scaling and contrast, persisted via `shared_preferences`.

## Developer Workflows
- **Build:** Use standard Flutter commands (`flutter run`, `flutter build <platform>`). No custom build scripts detected.
- **Test:** Widget tests in `test/widget_test.dart`. Run with `flutter test`.
- **Debug:** For camera/ML, ensure the WebSocket server is running at the configured IP (`_wsUrl` in `CameraScreen`).
- **Assets:** All ML models, images, audio, and videos are in `assets/` and referenced in code. Update `pubspec.yaml` if adding new assets.

## Project-Specific Patterns
- **Navigation:** Main tabs are switched via index; non-tab screens (e.g., Dictionary) are pushed as new pages.
- **State Providers:** Always wrap the app in `MultiProvider` (see `main.dart`). Use `ChangeNotifierProvider` for new state objects.
- **Preferences:** Persist user display settings and login state with `shared_preferences`.
- **Social Login:** Use `AuthService` methods for Google/Facebook sign-in. Extend `UserProfile` for new auth sources.
- **ML Integration:** Camera frames are sent to a WebSocket server for prediction. Update `_wsUrl` in `CameraScreen` for server changes.

## External Dependencies
- **Flutter packages:** See `pubspec.yaml` for all dependencies (camera, tflite_flutter, provider, etc.).
- **WebSocket server:** Required for real-time hand detection. Not included in this repo.
- **YouTube videos:** Used for learning content in `LearnScreen`.

## Conventions & Tips
- **File Organization:**
  - `lib/screens/` for UI pages
  - `lib/models/` for data models
  - `lib/services/` for business logic
  - `lib/viewmodels/` for stateful logic
  - `lib/widgets/` for reusable UI components
- **Assets:** Reference assets with relative paths (e.g., `assets/images/signs/A.png`).
- **Adding Features:** Follow the Provider pattern for new stateful features. Add new screens to `MainScreen` or push as needed.
- **Testing:** Place widget tests in `test/`. Use `flutter test` for execution.

## Key Files
- `lib/main.dart`: App entry, provider setup
- `lib/screens/main_screen.dart`: Main navigation
- `lib/screens/camera_screen.dart`: Camera & ML integration
- `lib/services/auth_service.dart`: Social login
- `lib/widgets/display_manager.dart`: Display settings
- `pubspec.yaml`: Dependencies & assets

---

If any section is unclear or missing important project-specific details, please provide feedback to improve these instructions.