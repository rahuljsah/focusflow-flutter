# FocusFlow — Pomodoro Timer & Habit Tracker (Flutter)

[![CI](https://img.shields.io/badge/CI-GitHub%20Actions-blue)](#testing)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A local-first **Flutter** productivity app combining a custom-painted Pomodoro focus timer, priority task queue, daily habit streak tracker, and 7-day focus analytics. Built with Material 3 theming (light/dark), responsive navigation (`NavigationBar` on mobile, `NavigationRail` on tablet/desktop), and clean repository-backed state management.

## Features

- **Custom Pomodoro Timer** — Animated circular progress ring built with `CustomPainter`, tick marks, Focus / Short Break / Long Break cycle transitions, and customizable durations.
- **Task Queue Linked to Sessions** — Create prioritized tasks, track estimated vs. completed pomodoros, and bind an active task to the timer.
- **Habit Streak Tracker** — Toggle daily completions across a rolling 7-day strip with automatic consecutive streak calculation.
- **Insights & History** — 7-day focus minutes bar chart, best streak KPI, and recent session log.
- **Offline Persistence** — Clean `FocusStorage` abstraction backed by `shared_preferences` in production and `InMemoryFocusStorage` for fast deterministic tests.

## Architecture

```mermaid
flowchart LR
    UI["Screens & Widgets"] --> Ctrl["FocusController (ChangeNotifier)"]
    Ctrl --> Models["Immutable Models & Helpers"]
    Ctrl --> Store["FocusStorage Interface"]
    Store --> Prefs["SharedPreferencesFocusStorage"]
    Store --> Mem["InMemoryFocusStorage (Tests)"]
```

## Project Structure

```text
lib/
  app.dart                     # Responsive shell & MaterialApp wiring
  main.dart                    # App entrypoint
  models/focus_models.dart     # FocusTask, Habit, FocusSession, FocusSettings
  services/storage_service.dart# FocusStorage interface & implementations
  state/focus_controller.dart  # Timer loop, CRUD actions & analytics getters
  theme/app_theme.dart         # Material 3 light & dark themes
  widgets/timer_ring.dart      # CustomPainter circular timer widget
  screens/                     # Timer, Tasks, Habits, Insights screens
test/
  focus_controller_test.dart   # Unit tests (streaks, timer, persistence)
  widget_test.dart             # Widget test (navigation, theme toggle)
```

## Quick Start

```bash
flutter pub get
flutter run
```

## Testing

```bash
flutter analyze
flutter test
```

## Roadmap

- Local completion notifications & sound cues
- Home-screen widget support (iOS / Android)
- JSON backup & restore export

## License

MIT © 2026 Rahul Kumar
