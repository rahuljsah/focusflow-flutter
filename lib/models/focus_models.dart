import 'package:flutter/material.dart';

enum FocusMode {
  focus('Focus', 25, Color(0xFF4F46E5)),
  shortBreak('Short Break', 5, Color(0xFF0D9488)),
  longBreak('Long Break', 15, Color(0xFF0284C7));

  const FocusMode(this.label, this.defaultMinutes, this.accent);

  final String label;
  final int defaultMinutes;
  final Color accent;
}

enum TaskPriority {
  high('High', Color(0xFFDC2626)),
  medium('Medium', Color(0xFFD97706)),
  low('Low', Color(0xFF059669));

  const TaskPriority(this.label, this.color);

  final String label;
  final Color color;
}

class FocusSettings {
  const FocusSettings({
    this.focusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.sessionsBeforeLongBreak = 4,
    this.darkMode = false,
  });

  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int sessionsBeforeLongBreak;
  final bool darkMode;

  int minutesFor(FocusMode mode) => switch (mode) {
    FocusMode.focus => focusMinutes,
    FocusMode.shortBreak => shortBreakMinutes,
    FocusMode.longBreak => longBreakMinutes,
  };

  FocusSettings copyWith({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? sessionsBeforeLongBreak,
    bool? darkMode,
  }) {
    return FocusSettings(
      focusMinutes: focusMinutes ?? this.focusMinutes,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      sessionsBeforeLongBreak:
          sessionsBeforeLongBreak ?? this.sessionsBeforeLongBreak,
      darkMode: darkMode ?? this.darkMode,
    );
  }

  Map<String, dynamic> toJson() => {
    'focusMinutes': focusMinutes,
    'shortBreakMinutes': shortBreakMinutes,
    'longBreakMinutes': longBreakMinutes,
    'sessionsBeforeLongBreak': sessionsBeforeLongBreak,
    'darkMode': darkMode,
  };

  factory FocusSettings.fromJson(Map<String, dynamic> json) => FocusSettings(
    focusMinutes: (json['focusMinutes'] as num?)?.toInt() ?? 25,
    shortBreakMinutes: (json['shortBreakMinutes'] as num?)?.toInt() ?? 5,
    longBreakMinutes: (json['longBreakMinutes'] as num?)?.toInt() ?? 15,
    sessionsBeforeLongBreak:
        (json['sessionsBeforeLongBreak'] as num?)?.toInt() ?? 4,
    darkMode: json['darkMode'] as bool? ?? false,
  );
}

class FocusTask {
  const FocusTask({
    required this.id,
    required this.title,
    this.priority = TaskPriority.medium,
    this.estimatedPomodoros = 2,
    this.completedPomodoros = 0,
    this.isDone = false,
  });

  final String id;
  final String title;
  final TaskPriority priority;
  final int estimatedPomodoros;
  final int completedPomodoros;
  final bool isDone;

  FocusTask copyWith({
    String? id,
    String? title,
    TaskPriority? priority,
    int? estimatedPomodoros,
    int? completedPomodoros,
    bool? isDone,
  }) {
    return FocusTask(
      id: id ?? this.id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      estimatedPomodoros: estimatedPomodoros ?? this.estimatedPomodoros,
      completedPomodoros: completedPomodoros ?? this.completedPomodoros,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'priority': priority.name,
    'estimatedPomodoros': estimatedPomodoros,
    'completedPomodoros': completedPomodoros,
    'isDone': isDone,
  };

  factory FocusTask.fromJson(Map<String, dynamic> json) => FocusTask(
    id: json['id'] as String,
    title: json['title'] as String,
    priority: TaskPriority.values.firstWhere(
      (p) => p.name == json['priority'],
      orElse: () => TaskPriority.medium,
    ),
    estimatedPomodoros: (json['estimatedPomodoros'] as num?)?.toInt() ?? 2,
    completedPomodoros: (json['completedPomodoros'] as num?)?.toInt() ?? 0,
    isDone: json['isDone'] as bool? ?? false,
  );
}

class Habit {
  const Habit({
    required this.id,
    required this.name,
    this.goalMinutes = 20,
    this.completedDates = const <String>{},
  });

  final String id;
  final String name;
  final int goalMinutes;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) =>
      completedDates.contains(dateKey(date));

  int currentStreak([DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!completedDates.contains(dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (completedDates.contains(dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Habit copyWith({
    String? id,
    String? name,
    int? goalMinutes,
    Set<String>? completedDates,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      goalMinutes: goalMinutes ?? this.goalMinutes,
      completedDates: completedDates ?? this.completedDates,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'goalMinutes': goalMinutes,
    'completedDates': completedDates.toList()..sort(),
  };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
    id: json['id'] as String,
    name: json['name'] as String,
    goalMinutes: (json['goalMinutes'] as num?)?.toInt() ?? 20,
    completedDates: ((json['completedDates'] as List<dynamic>?) ?? const [])
        .map((e) => e.toString())
        .toSet(),
  );
}

class FocusSession {
  const FocusSession({
    required this.id,
    required this.mode,
    required this.durationMinutes,
    required this.completedAt,
    this.taskTitle,
  });

  final String id;
  final FocusMode mode;
  final int durationMinutes;
  final DateTime completedAt;
  final String? taskTitle;

  Map<String, dynamic> toJson() => {
    'id': id,
    'mode': mode.name,
    'durationMinutes': durationMinutes,
    'completedAt': completedAt.toIso8601String(),
    'taskTitle': taskTitle,
  };

  factory FocusSession.fromJson(Map<String, dynamic> json) => FocusSession(
    id: json['id'] as String,
    mode: FocusMode.values.firstWhere(
      (m) => m.name == json['mode'],
      orElse: () => FocusMode.focus,
    ),
    durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 25,
    completedAt: DateTime.parse(json['completedAt'] as String),
    taskTitle: json['taskTitle'] as String?,
  );
}

String dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String formatClock(int totalSeconds) {
  final clamped = totalSeconds < 0 ? 0 : totalSeconds;
  final minutes = (clamped ~/ 60).toString().padLeft(2, '0');
  final seconds = (clamped % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
