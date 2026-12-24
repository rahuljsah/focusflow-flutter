import 'package:flutter/material.dart';

import '../models/focus_models.dart';
import '../state/focus_controller.dart';
import '../widgets/timer_ring.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key, required this.controller});

  final FocusController controller;

  @override
  Widget build(BuildContext context) {
    final mode = controller.mode;
    final activeTask = controller.activeTask;
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            children: [
              SegmentedButton<FocusMode>(
                segments: FocusMode.values
                    .map(
                      (m) => ButtonSegment<FocusMode>(
                        value: m,
                        label: Text(m.label),
                      ),
                    )
                    .toList(),
                selected: {mode},
                onSelectionChanged: (selection) =>
                    controller.setMode(selection.first),
              ),
              const SizedBox(height: 28),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 32,
                  ),
                  child: Column(
                    children: [
                      TimerRing(
                        progress: controller.progress,
                        timeLabel: formatClock(controller.remainingSeconds),
                        modeLabel: mode.label,
                        accent: mode.accent,
                        isRunning: controller.isRunning,
                      ),
                      const SizedBox(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton.filledTonal(
                            tooltip: 'Reset timer',
                            onPressed: controller.resetTimer,
                            icon: const Icon(Icons.replay_rounded),
                          ),
                          const SizedBox(width: 16),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: mode.accent,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(156, 52),
                            ),
                            onPressed: controller.toggleTimer,
                            icon: Icon(
                              controller.isRunning
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            label: Text(
                              controller.isRunning ? 'Pause' : 'Start Focus',
                            ),
                          ),
                          const SizedBox(width: 16),
                          IconButton.filledTonal(
                            tooltip: 'Skip to next phase',
                            onPressed: controller.skipToNext,
                            icon: const Icon(Icons.skip_next_rounded),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: Icon(Icons.track_changes_rounded, color: mode.accent),
                  title: Text(activeTask?.title ?? 'No active task selected'),
                  subtitle: Text(
                    activeTask == null
                        ? 'Pick a task in the Tasks tab to track pomodoros'
                        : '${activeTask.completedPomodoros}/${activeTask.estimatedPomodoros} pomodoros completed',
                  ),
                  trailing: IconButton(
                    tooltip: 'Customize durations',
                    onPressed: () => _openSettingsSheet(context),
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatPill(
                      label: 'Today Focus',
                      value: '${controller.todayFocusMinutes} min',
                      icon: Icons.schedule_rounded,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatPill(
                      label: 'Sessions',
                      value: '${controller.todayFocusSessions}',
                      icon: Icons.local_fire_department_rounded,
                      color: const Color(0xFF0D9488),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSettingsSheet(BuildContext context) async {
    var focus = controller.settings.focusMinutes;
    var shortBreak = controller.settings.shortBreakMinutes;
    var longBreak = controller.settings.longBreakMinutes;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Timer Durations',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  _DurationSlider(
                    label: 'Focus',
                    value: focus,
                    min: 5,
                    max: 90,
                    onChanged: (v) => setModalState(() => focus = v),
                  ),
                  _DurationSlider(
                    label: 'Short Break',
                    value: shortBreak,
                    min: 1,
                    max: 20,
                    onChanged: (v) => setModalState(() => shortBreak = v),
                  ),
                  _DurationSlider(
                    label: 'Long Break',
                    value: longBreak,
                    min: 5,
                    max: 45,
                    onChanged: (v) => setModalState(() => longBreak = v),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        controller.updateDurations(
                          focusMinutes: focus,
                          shortBreakMinutes: shortBreak,
                          longBreakMinutes: longBreak,
                        );
                        Navigator.of(context).pop();
                      },
                      child: const Text('Save Durations'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _DurationSlider extends StatelessWidget {
  const _DurationSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 96, child: Text(label)),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            label: '$value min',
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        SizedBox(width: 52, child: Text('$value m', textAlign: TextAlign.end)),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.14),
              foregroundColor: color,
              child: Icon(icon, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(label, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
