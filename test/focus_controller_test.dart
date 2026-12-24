import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/models/focus_models.dart';
import 'package:focusflow/services/storage_service.dart';
import 'package:focusflow/state/focus_controller.dart';

void main() {
  test('habit streak counts consecutive days including yesterday', () {
    final today = DateTime(2026, 12, 24);
    final habit = Habit(
      id: 'h1',
      name: 'Read',
      completedDates: {
        dateKey(DateTime(2026, 12, 23)),
        dateKey(DateTime(2026, 12, 22)),
        dateKey(DateTime(2026, 12, 21)),
      },
    );
    expect(habit.currentStreak(today), 3);
  });

  test('completing a focus session logs history and increments task', () async {
    final storage = InMemoryFocusStorage();
    final controller = FocusController(storage);
    await controller.load();

    final beforeSessions = controller.sessions.length;
    final initialPomodoros = controller.activeTask!.completedPomodoros;

    controller.tick(controller.remainingSeconds);

    expect(controller.sessions.length, beforeSessions + 1);
    expect(controller.mode, FocusMode.shortBreak);
    expect(controller.activeTask!.completedPomodoros, initialPomodoros + 1);
  });

  test('tasks and habits persist across controller reloads', () async {
    final storage = InMemoryFocusStorage();
    final first = FocusController(storage);
    await first.load();
    first.addTask(
      title: 'Ship portfolio repo',
      priority: TaskPriority.high,
      estimatedPomodoros: 4,
    );
    first.addHabit(name: 'Write tests', goalMinutes: 30);

    final second = FocusController(storage);
    await second.load();

    expect(second.tasks.any((t) => t.title == 'Ship portfolio repo'), isTrue);
    expect(second.habits.any((h) => h.name == 'Write tests'), isTrue);
  });
}
