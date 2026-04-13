import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/task_service.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key, this.taskService});

  final TaskService? taskService;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  late final TaskService _service;
  final TextEditingController _taskController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  final Set<String> _expandedIds = <String>{};

  @override
  void initState() {
    super.initState();
    _service = widget.taskService ?? TaskService();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _taskController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String get _searchQuery => _searchController.text.trim().toLowerCase();

  List<Task> _filterTasks(List<Task> tasks) {
    if (_searchQuery.isEmpty) return tasks;
    return tasks
        .where((t) => t.title.toLowerCase().contains(_searchQuery))
        .toList();
  }

  Future<void> _addTask() async {
    final title = _taskController.text.trim();
    if (title.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a task name.')),
      );
      return;
    }
    await _service.addTask(title);
    _taskController.clear();
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _toggleTask(Task task) async {
    await _service.updateTask(task.copyWith(isCompleted: !task.isCompleted));
  }

  Future<void> _toggleSubtask(Task task, Subtask sub) async {
    final next = task.subtasks
        .map(
          (s) => s.id == sub.id
              ? s.copyWith(isCompleted: !s.isCompleted)
              : s,
        )
        .toList();
    await _service.updateTask(task.copyWith(subtasks: next));
  }

  Future<void> _removeSubtask(Task task, Subtask sub) async {
    final next = task.subtasks.where((s) => s.id != sub.id).toList();
    await _service.updateTask(task.copyWith(subtasks: next));
  }

  Future<bool> _confirmDeleteTask(String title) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text(
          title.isEmpty
              ? 'This task will be removed from Firestore.'
              : 'Delete "$title"? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _deleteTask(Task task) async {
    final ok = await _confirmDeleteTask(task.title);
    if (!ok || !mounted) return;
    await _service.deleteTask(task.id);
    setState(() {
      _expandedIds.remove(task.id);
    });
  }

  void _toggleExpanded(String id) {
    setState(() {
      if (_expandedIds.contains(id)) {
        _expandedIds.remove(id);
      } else {
        _expandedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Manager'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search tasks',
                hintText: 'Filter by title…',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.search,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    decoration: const InputDecoration(
                      labelText: 'New task',
                      hintText: 'What do you need to do?',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: _addTask,
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder<List<Task>>(
                stream: _service.streamTasks(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Something went wrong.\n${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final all = snapshot.data ?? const <Task>[];
                  final visible = _filterTasks(all);

                  if (all.isEmpty) {
                    return const Center(
                      child: Text(
                        'No tasks yet — add one above!',
                        style: TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  if (visible.isEmpty) {
                    return Center(
                      child: Text(
                        _searchQuery.isEmpty
                            ? 'No tasks yet — add one above!'
                            : 'No tasks match your search.',
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final task = visible[index];
                      final expanded = _expandedIds.contains(task.id);
                      return AnimatedOpacity(
                        opacity: 1,
                        duration: const Duration(milliseconds: 200),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Dismissible(
                            key: ValueKey('task_${task.id}'),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (_) async {
                              return _confirmDeleteTask(task.title);
                            },
                            onDismissed: (_) async {
                              await _service.deleteTask(task.id);
                              if (mounted) {
                                setState(() {
                                  _expandedIds.remove(task.id);
                                });
                              }
                            },
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              color: Theme.of(context).colorScheme.error,
                              child: Icon(
                                Icons.delete_outline,
                                color: Theme.of(context).colorScheme.onError,
                              ),
                            ),
                            child: Card(
                              child: Column(
                                children: [
                                  ListTile(
                                    leading: Checkbox(
                                      value: task.isCompleted,
                                      onChanged: (_) => _toggleTask(task),
                                    ),
                                    title: Text(
                                      task.title,
                                      style: TextStyle(
                                        decoration: task.isCompleted
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: task.isCompleted
                                            ? Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant
                                            : null,
                                      ),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: expanded
                                              ? 'Hide subtasks'
                                              : 'Show subtasks',
                                          onPressed: () =>
                                              _toggleExpanded(task.id),
                                          icon: Icon(
                                            expanded
                                                ? Icons.expand_less
                                                : Icons.expand_more,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Delete task',
                                          onPressed: () => _deleteTask(task),
                                          icon:
                                              const Icon(Icons.delete_outline),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (expanded)
                                    _SubtaskPanel(
                                      task: task,
                                      onToggleSubtask: _toggleSubtask,
                                      onRemoveSubtask: _removeSubtask,
                                      onAddSubtask: (t, title) async {
                                        final id =
                                            'st_${DateTime.now().microsecondsSinceEpoch}_${t.id.hashCode}';
                                        final next = [
                                          ...t.subtasks,
                                          Subtask(
                                            id: id,
                                            title: title,
                                            isCompleted: false,
                                          ),
                                        ];
                                        await _service.updateTask(
                                          t.copyWith(subtasks: next),
                                        );
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubtaskPanel extends StatefulWidget {
  const _SubtaskPanel({
    required this.task,
    required this.onToggleSubtask,
    required this.onRemoveSubtask,
    required this.onAddSubtask,
  });

  final Task task;
  final Future<void> Function(Task task, Subtask sub) onToggleSubtask;
  final Future<void> Function(Task task, Subtask sub) onRemoveSubtask;
  final Future<void> Function(Task task, String title) onAddSubtask;

  @override
  State<_SubtaskPanel> createState() => _SubtaskPanelState();
}

class _SubtaskPanelState extends State<_SubtaskPanel> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _controller.text.trim();
    if (title.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Subtask title cannot be empty.')),
      );
      return;
    }
    await widget.onAddSubtask(widget.task, title);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (task.subtasks.isEmpty)
            Text(
              'No subtasks yet.',
              style: Theme.of(context).textTheme.bodySmall,
            )
          else
            ...task.subtasks.map(
              (s) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Checkbox(
                  value: s.isCompleted,
                  onChanged: (_) => widget.onToggleSubtask(task, s),
                ),
                title: Text(
                  s.title,
                  style: TextStyle(
                    decoration:
                        s.isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => widget.onRemoveSubtask(task, s),
                  tooltip: 'Remove subtask',
                ),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    labelText: 'New subtask',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _submit,
                child: const Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
