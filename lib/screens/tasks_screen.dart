import 'package:flutter/material.dart';

import '../models/focus_models.dart';
import '../state/focus_controller.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, required this.controller});

  final FocusController controller;

  @override
  Widget build(BuildContext context) {
    final tasks = controller.tasks;
    final completedCount = tasks.where((t) => t.isDone).length;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTaskDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Task'),
      ),
      body: tasks.isEmpty
          ? const Center(child: Text('No tasks yet. Add your first focus goal.'))
          : Column(
              children: [
                if (completedCount > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$completedCount completed',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        TextButton.icon(
                          onPressed: controller.clearCompletedTasks,
                          icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                          label: const Text('Clear done'),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    itemCount: tasks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      final isSelected = controller.activeTaskId == task.id;
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(
                                    context,
                                  ).colorScheme.outlineVariant.withValues(alpha: 0.4),
                            width: isSelected ? 1.8 : 1,
                          ),
                        ),
                        child: ListTile(
                          onTap: () => controller.selectActiveTask(task.id),
                          leading: Checkbox(
                            value: task.isDone,
                            onChanged: (_) => controller.toggleTaskDone(task.id),
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration: task.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _PriorityBadge(priority: task.priority),
                              Text(
                                '${task.completedPomodoros}/${task.estimatedPomodoros} pomodoros',
                              ),
                              if (isSelected)
                                const Text(
                                  'Active',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                            ],
                          ),
                          trailing: IconButton(
                            tooltip: 'Delete task',
                            onPressed: () => controller.deleteTask(task.id),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _showAddTaskDialog(BuildContext context) async {
    final titleController = TextEditingController();
    var priority = TaskPriority.medium;
    var estimate = 2;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('New Focus Task'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Task title',
                      hintText: 'e.g. Ship onboarding flow',
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<TaskPriority>(
                    initialValue: priority,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: TaskPriority.values
                        .map(
                          (p) => DropdownMenuItem(value: p, child: Text(p.label)),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setDialogState(() => priority = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Estimated pomodoros'),
                      Row(
                        children: [
                          IconButton(
                            onPressed: estimate > 1
                                ? () => setDialogState(() => estimate--)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('$estimate'),
                          IconButton(
                            onPressed: estimate < 12
                                ? () => setDialogState(() => estimate++)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    controller.addTask(
                      title: titleController.text,
                      priority: priority,
                      estimatedPomodoros: estimate,
                    );
                    Navigator.of(context).pop();
                  },
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );
    titleController.dispose();
  }
}

class _PriorityBadge extends StatelessWidget {
  const _PriorityBadge({required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: priority.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        priority.label,
        style: TextStyle(
          color: priority.color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
