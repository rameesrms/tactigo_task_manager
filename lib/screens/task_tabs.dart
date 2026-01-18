import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../models/task.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';

class TaskTabs extends StatelessWidget {
  const TaskTabs({super.key});

  @override
  Widget build(BuildContext context) {
    // Determine screen width for responsive FAB content
    final isWide = MediaQuery.of(context).size.width > 600;

    return DefaultTabController(
      length: 2,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth > 800 ? 700.0 : double.infinity;

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Scaffold(
                appBar: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.label,
                  tabs: const [
                    Tab(text: 'Upcoming'),
                    Tab(text: 'Done'),
                  ],
                ),
                floatingActionButton: FloatingActionButton.extended(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddTaskScreen()),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 26),
                  // label: const Text('New Task'),
                ),
                body: StreamBuilder<List<Task>>(
                  stream: context.watch<TaskProvider>().taskStream(),
                  builder: (context, snapshot) {
                    final tasks = snapshot.data ?? [];

                    final upcoming = tasks.where((t) => !t.isCompleted).toList()
                      ..sort((a, b) => a.dueAt.compareTo(b.dueAt));

                    // Show completed tasks sorted by most recently due
                    final completed = tasks.where((t) => t.isCompleted).toList()
                      ..sort((a, b) => b.dueAt.compareTo(a.dueAt));

                    return TabBarView(
                      children: [
                        _TaskList(upcoming, emptyMessage: 'No upcoming tasks.'),
                        _TaskList(
                          completed,
                          emptyMessage: 'No completed tasks yet.',
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TaskList extends StatelessWidget {
  final List<Task> list;
  final String emptyMessage;
  const _TaskList(this.list, {required this.emptyMessage});

  @override
  Widget build(BuildContext context) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_alt_rounded,
              size: 64,
              color: Theme.of(context).disabledColor.withOpacity(0.2),
            ),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).disabledColor,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      itemCount: list.length,
      itemBuilder: (_, i) => TaskCard(task: list[i]),
    );
  }
}
