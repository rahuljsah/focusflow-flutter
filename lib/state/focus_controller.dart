import 'dart:async';

import 'package:flutter/material.dart';

import '../models/focus_models.dart';
import '../services/storage_service.dart';

class FocusController extends ChangeNotifier {
  FocusController(this._storage);

  final FocusStorage _storage;

  FocusSettings _settings = const FocusSettings();
  FocusMode _mode = FocusMode.focus;
  int _remainingSeconds = 25 * 60;
  bool _isRunning = false;
  int _completedFocusInCycle = 0;
  String? _activeTaskId;
  List<FocusTask> _tasks = [];
  List<Habit> _habits = [];
  List<FocusSession> _sessions = [];
  Timer? _timer;
  bool _isLoaded = false;

  FocusSettings get settings => _settings;
  FocusMode get mode => _mode;
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  int get totalModeSeconds => _settings.minutesFor(_mode) * 60;
  double get progress {
    final total = totalModeSeconds;
    if (total <= 0) return 0;
    return (1 - (_remainingSeconds / total)).clamp(0.0, 1.0);
  }

  String? get activeTaskId => _activeTaskId;
  FocusTask? get activeTask {
    if (_activeTaskId == null) return null;
    for (final task in _tasks) {
      if (task.id == _activeTaskId) return task;
    }
    return null;
  }

  List<FocusTask> get tasks => List.unmodifiable(_tasks);
  List<Habit> get habits => List.unmodifiable(_habits);
  List<FocusSession> get sessions => List.unmodifiable(_sessions);
  bool get isLoaded => _isLoaded;
  ThemeMode get themeMode =>
      _settings.darkMode ? ThemeMode.dark : ThemeMode.light;

  int get todayFocusMinutes {
    final today = dateKey(DateTime.now());
    return _sessions
        .where(
          (s) => s.mode == FocusMode.focus && dateKey(s.completedAt) == today,
        )
        .fold(0, (sum, s) => sum + s.durationMinutes);
  }

  int get todayFocusSessions {
    final today = dateKey(DateTime.now());
    return _sessions
        .where(
          (s) => s.mode == FocusMode.focus && dateKey(s.completedAt) == today,
        )
        .length;
  }

  int get completedHabitsToday {
    final today = DateTime.now();
    return _habits.where((h) => h.isCompletedOn(today)).length;
  }

  List<MapEntry<DateTime, int>> get lastSevenDaysMinutes {
    final now = DateTime.now();
    final entries = <MapEntry<DateTime, int>>[];
    for (var offset = 6; offset >= 0; offset--) {
      final day = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: offset));
      final key = dateKey(day);
      final mins = _sessions
          .where(
            (s) => s.mode == FocusMode.focus && dateKey(s.completedAt) == key,
          )
          .fold(0, (sum, s) => sum + s.durationMinutes);
      entries.add(MapEntry(day, mins));
    }
    return entries;
  }

  Future<void> load() async {
    final data = await _storage.readState();
    if (data == null) {
      _seedDefaults();
      _isLoaded = true;
      await _persist();
      notifyListeners();
      return;
    }
    try {
      final settingsMap = data['settings'] as Map<String, dynamic>?;
      if (settingsMap != null) {
        _settings = FocusSettings.fromJson(settingsMap);
      }
      final tasksList = data['tasks'] as List<dynamic>?;
      _tasks = (tasksList ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(FocusTask.fromJson)
          .toList();
      final habitsList = data['habits'] as List<dynamic>?;
      _habits = (habitsList ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Habit.fromJson)
          .toList();
      final sessionsList = data['sessions'] as List<dynamic>?;
      _sessions = (sessionsList ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(FocusSession.fromJson)
          .toList();
      _activeTaskId = data['activeTaskId'] as String?;
    } catch (_) {
      _seedDefaults();
    }
    _remainingSeconds = _settings.minutesFor(_mode) * 60;
    _isLoaded = true;
    notifyListeners();
  }

  void _seedDefaults() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _tasks = [
      const FocusTask(
        id: 'task-1',
        title: 'Design API schema & endpoints',
        priority: TaskPriority.high,
        estimatedPomodoros: 3,
        completedPomodoros: 1,
      ),
      const FocusTask(
        id: 'task-2',
        title: 'Write widget tests for timer screen',
        priority: TaskPriority.medium,
        estimatedPomodoros: 2,
      ),
      const FocusTask(
        id: 'task-3',
        title: 'Review pull request feedback',
        priority: TaskPriority.low,
        estimatedPomodoros: 1,
      ),
    ];
    _activeTaskId = 'task-1';
    _habits = [
      Habit(
        id: 'habit-1',
        name: 'Deep coding block',
        goalMinutes: 60,
        completedDates: {
          dateKey(today),
          dateKey(today.subtract(const Duration(days: 1))),
          dateKey(today.subtract(const Duration(days: 2))),
        },
      ),
      Habit(
        id: 'habit-2',
        name: 'Read technical docs',
        goalMinutes: 25,
        completedDates: {
          dateKey(today.subtract(const Duration(days: 1))),
          dateKey(today.subtract(const Duration(days: 2))),
          dateKey(today.subtract(const Duration(days: 3))),
          dateKey(today.subtract(const Duration(days: 4))),
        },
      ),
      Habit(
        id: 'habit-3',
        name: 'Evening stretch & reset',
        goalMinutes: 15,
        completedDates: {dateKey(today)},
      ),
    ];
    _sessions = [
      FocusSession(
        id: 'sess-1',
        mode: FocusMode.focus,
        durationMinutes: 25,
        completedAt: now.subtract(const Duration(hours: 2)),
        taskTitle: 'Design API schema & endpoints',
      ),
      FocusSession(
        id: 'sess-2',
        mode: FocusMode.focus,
        durationMinutes: 25,
        completedAt: now.subtract(const Duration(days: 1, hours: 1)),
        taskTitle: 'Refactor state management',
      ),
      FocusSession(
        id: 'sess-3',
        mode: FocusMode.focus,
        durationMinutes: 50,
        completedAt: now.subtract(const Duration(days: 2, hours: 3)),
        taskTitle: 'Sprint planning notes',
      ),
      FocusSession(
        id: 'sess-4',
        mode: FocusMode.focus,
        durationMinutes: 25,
        completedAt: now.subtract(const Duration(days: 4, hours: 2)),
        taskTitle: 'CI pipeline cleanup',
      ),
    ];
  }

  void setMode(FocusMode mode) {
    _pauseInternal();
    _mode = mode;
    _remainingSeconds = _settings.minutesFor(mode) * 60;
    notifyListeners();
  }

  void toggleTimer() {
    if (_isRunning) {
      pause();
    } else {
      start();
    }
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    notifyListeners();
  }

  void pause() {
    _pauseInternal();
    notifyListeners();
  }

  void resetTimer() {
    _pauseInternal();
    _remainingSeconds = _settings.minutesFor(_mode) * 60;
    notifyListeners();
  }

  void skipToNext() {
    _completeCurrentSession(recordSession: false);
  }

  @visibleForTesting
  void tick([int seconds = 1]) {
    if (_remainingSeconds <= seconds) {
      _remainingSeconds = 0;
      _completeCurrentSession(recordSession: true);
      return;
    }
    _remainingSeconds -= seconds;
    notifyListeners();
  }

  void _completeCurrentSession({required bool recordSession}) {
    _pauseInternal();
    final finishedMode = _mode;
    final currentTask = activeTask;

    if (recordSession) {
      _sessions.insert(
        0,
        FocusSession(
          id: 'sess-${DateTime.now().microsecondsSinceEpoch}',
          mode: finishedMode,
          durationMinutes: _settings.minutesFor(finishedMode),
          completedAt: DateTime.now(),
          taskTitle: finishedMode == FocusMode.focus ? currentTask?.title : null,
        ),
      );
      if (finishedMode == FocusMode.focus && currentTask != null) {
        final index = _tasks.indexWhere((t) => t.id == currentTask.id);
        if (index != -1) {
          _tasks[index] = currentTask.copyWith(
            completedPomodoros: currentTask.completedPomodoros + 1,
          );
        }
      }
      _persist();
    }

    if (finishedMode == FocusMode.focus) {
      _completedFocusInCycle++;
      if (_completedFocusInCycle >= _settings.sessionsBeforeLongBreak) {
        _completedFocusInCycle = 0;
        _mode = FocusMode.longBreak;
      } else {
        _mode = FocusMode.shortBreak;
      }
    } else {
      _mode = FocusMode.focus;
    }
    _remainingSeconds = _settings.minutesFor(_mode) * 60;
    notifyListeners();
  }

  void toggleTheme() {
    _settings = _settings.copyWith(darkMode: !_settings.darkMode);
    _persist();
    notifyListeners();
  }

  void updateDurations({
    required int focusMinutes,
    required int shortBreakMinutes,
    required int longBreakMinutes,
  }) {
    _settings = _settings.copyWith(
      focusMinutes: focusMinutes.clamp(1, 120),
      shortBreakMinutes: shortBreakMinutes.clamp(1, 30),
      longBreakMinutes: longBreakMinutes.clamp(5, 60),
    );
    if (!_isRunning) {
      _remainingSeconds = _settings.minutesFor(_mode) * 60;
    }
    _persist();
    notifyListeners();
  }

  void addTask({
    required String title,
    TaskPriority priority = TaskPriority.medium,
    int estimatedPomodoros = 2,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    final task = FocusTask(
      id: 'task-${DateTime.now().microsecondsSinceEpoch}',
      title: trimmed,
      priority: priority,
      estimatedPomodoros: estimatedPomodoros.clamp(1, 12),
    );
    _tasks.insert(0, task);
    _activeTaskId ??= task.id;
    _persist();
    notifyListeners();
  }

  void toggleTaskDone(String id) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final current = _tasks[idx];
    _tasks[idx] = current.copyWith(isDone: !current.isDone);
    _persist();
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    if (_activeTaskId == id) {
      _activeTaskId = _tasks.isNotEmpty ? _tasks.first.id : null;
    }
    _persist();
    notifyListeners();
  }

  int clearCompletedTasks() {
    final before = _tasks.length;
    _tasks.removeWhere((t) => t.isDone);
    final removed = before - _tasks.length;
    if (removed > 0) {
      if (_activeTaskId != null && !_tasks.any((t) => t.id == _activeTaskId)) {
        _activeTaskId = _tasks.isNotEmpty ? _tasks.first.id : null;
      }
      _persist();
      notifyListeners();
    }
    return removed;
  }

  void selectActiveTask(String? id) {
    _activeTaskId = id;
    _persist();
    notifyListeners();
  }

  void addHabit({required String name, int goalMinutes = 20}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.insert(
      0,
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        goalMinutes: goalMinutes.clamp(5, 240),
      ),
    );
    _persist();
    notifyListeners();
  }

  void toggleHabitForDate(String id, DateTime date) {
    final idx = _habits.indexWhere((h) => h.id == id);
    if (idx == -1) return;
    final habit = _habits[idx];
    final key = dateKey(date);
    final updated = Set<String>.from(habit.completedDates);
    if (!updated.remove(key)) {
      updated.add(key);
    }
    _habits[idx] = habit.copyWith(completedDates: updated);
    _persist();
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    _persist();
    notifyListeners();
  }

  void _pauseInternal() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
  }

  Future<void> _persist() async {
    await _storage.writeState({
      'settings': _settings.toJson(),
      'tasks': _tasks.map((t) => t.toJson()).toList(),
      'habits': _habits.map((h) => h.toJson()).toList(),
      'sessions': _sessions.take(100).map((s) => s.toJson()).toList(),
      'activeTaskId': _activeTaskId,
    });
  }

  @override
  void dispose() {
    _pauseInternal();
    super.dispose();
  }
}
