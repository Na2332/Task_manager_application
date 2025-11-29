# Copilot Instructions for Task Manager App

## Project Overview
- **Flutter mobile app** for task management, using Bloc for state management.
- Main features: add/edit/delete tasks, sort/search, error handling, and unit tests.

## Architecture & Key Components
- **Bloc Pattern**: State management via `TasksBloc`, `TasksEvent`, and `TasksState` in `lib/tasks/presentation/bloc/`.
- **Data Layer**: Local data access in `lib/tasks/data/local/`, models in `model/`, and repository logic in `repository/`.
- **UI Layer**: Screens in `lib/tasks/presentation/pages/`, widgets in `lib/tasks/presentation/widget/` and `lib/components/`.
- **Utilities**: Shared helpers in `lib/utils/` (e.g., date formatting, color palette, session management).

## Developer Workflows
- **Install dependencies**: `flutter pub get`
- **Run app**: `flutter run`
- **Run tests**: `flutter test` (see `test/functionality_test.dart` for coverage of add, update, delete)
- **Debugging**: Use Bloc's state transitions and error states (`LoadTaskFailure`, etc.) for troubleshooting.

## Project-Specific Patterns
- **Task Model**: Defined in `lib/tasks/data/local/model/task_model.dart`.
- **Error Handling**: Failure states are explicit (`LoadTaskFailure`, `AddTaskFailure`, etc.) and surfaced in UI.
- **Session Management**: User login/session logic in `lib/utils/session_manager.dart`.
- **UI Conventions**: Custom widgets and consistent color/font usage via `lib/utils/color_palette.dart` and `lib/utils/font_sizes.dart`.
- **Routing**: App navigation managed in `lib/routes/app_router.dart`.
- **Notifications**: Local notifications logic in `lib/local_notification.dart`.

## Integration Points
- **External Packages**: Uses `flutter_bloc`, `flutter_test`, and other Flutter ecosystem packages.
- **Platform Assets**: iOS launch images in `ios/Runner/Assets.xcassets/`, Android config in `android/`.

## Examples
- **Add Task**: Triggered via Bloc event, updates repository, and UI via state.
- **Error Display**: UI listens for failure states and shows SnackBar with error message.
- **Test Coverage**: `test/functionality_test.dart` covers all CRUD operations for tasks.

## File References
- Bloc: `lib/tasks/presentation/bloc/tasks_bloc.dart`
- Data Provider: `lib/tasks/data/local/data_sources/tasks_data_provider.dart`
- Repository: `lib/tasks/data/repository/task_repository.dart`
- Main UI: `lib/tasks/presentation/pages/tasks_screen.dart`
- Utilities: `lib/utils/`
- Tests: `test/functionality_test.dart`

---
**Feedback:** If any section is unclear or missing, please specify which workflows, patterns, or files need more detail.
