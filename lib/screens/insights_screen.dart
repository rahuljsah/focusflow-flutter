import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/focus_models.dart';
import '../state/focus_controller.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.controller});

  final FocusController controller;

  @override
  Widget build(BuildContext context) {
    final series = controller.lastSevenDaysMinutes;
    final totalWeek = series.fold<int>(0, (sum, e) => sum + e.value);
    final maxMinutes = math.max(
      60,
      series.fold<int>(0, (maxVal, e) => math.max(maxVal, e.value)),
    );
    final bestStreak = controller.habits.fold<int>(
      0,
      (best, h) => math.max(best, h.currentStreak()),
    );
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: '7-Day Focus',
                value: '$totalWeek min',
                icon: Icons.timer_outlined,
                color: const Color(0xFF4F46E5),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                label: 'Best Streak',
                value: '$bestStreak days',
                icon: Icons.local_fire_department_outlined,
                color: const Color(0xFFD97706),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Focus Minutes (Last 7 Days)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 168,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: series.map((entry) {
                      final ratio = (entry.value / maxMinutes).clamp(0.0, 1.0);
                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              entry.value > 0 ? '${entry.value}' : '',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: math.max(8, 120 * ratio),
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: entry.value > 0
                                    ? scheme.primary
                                    : scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _dayLabel(entry.key.weekday),
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Recent Sessions',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (controller.sessions.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('Complete a focus session to see your history here.'),
            ),
          )
        else
          for (final session in controller.sessions.take(10))
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: session.mode.accent.withValues(alpha: 0.14),
                  foregroundColor: session.mode.accent,
                  child: Icon(
                    session.mode == FocusMode.focus
                        ? Icons.center_focus_strong_rounded
                        : Icons.coffee_rounded,
                  ),
                ),
                title: Text(session.taskTitle ?? session.mode.label),
                subtitle: Text(
                  '${dateKey(session.completedAt)} • ${session.mode.label}',
                ),
                trailing: Text(
                  '${session.durationMinutes} min',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

String _dayLabel(int weekday) {
  return const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][weekday - 1];
}
