import 'package:material_ui/material_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';

import '../../database/app_database.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late final AppDatabase _database;

  List<Task> _tasks = [];
  List<Task> _deletedTasks = [];

  bool _loading = true;
  bool _showTrash = false;

  @override
  void initState() {
    super.initState();
    _database = AppDatabase();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await _database.getAllTasks();
    final deletedTasks = await _database.getDeletedTasks();

    if (!mounted) return;

    setState(() {
      _tasks = tasks;
      _deletedTasks = deletedTasks;
      _loading = false;
    });
  }

  Future<void> _addTask() async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    String priority = 'medium';

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF171721),
              title: const Text('Create a task'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'Task title',
                        hintText: 'What needs to be done?',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Add some details...',
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: priority,
                      decoration: const InputDecoration(labelText: 'Priority'),
                      items: const [
                        DropdownMenuItem(value: 'low', child: Text('Low')),
                        DropdownMenuItem(
                          value: 'medium',
                          child: Text('Medium'),
                        ),
                        DropdownMenuItem(value: 'high', child: Text('High')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            priority = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      Navigator.pop(context, true);
                    }
                  },
                  child: const Text('Create task'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true) {
      await _database.addTask(
        TasksCompanion.insert(
          id: const Uuid().v4(),
          title: titleController.text.trim(),
          description: Value(descriptionController.text.trim()),
          priority: Value(priority),
        ),
      );

      await _loadTasks();
    }

    titleController.dispose();
    descriptionController.dispose();
  }

  Future<void> _toggleTask(Task task) async {
    await _database.toggleTask(task.id, !task.isCompleted);

    await _loadTasks();
  }

  Future<void> _deleteTask(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF171721),
          title: const Text('Delete task?'),
          content: Text(
            'Are you sure you want to delete "${task.title}"?\n\n'
            'You can recover this task later from Trash.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Move to Trash'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await _database.deleteTask(task.id);
    await _loadTasks();

    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${task.title}" moved to Trash'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            await _database.restoreTask(task.id);
            await _loadTasks();
          },
        ),
      ),
    );
  }

  Future<void> _restoreTask(Task task) async {
    await _database.restoreTask(task.id);
    await _loadTasks();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${task.title}" restored successfully'),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _permanentlyDeleteTask(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF171721),
          title: const Text('Delete permanently?'),
          content: Text(
            '"${task.title}" will be permanently deleted. '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete forever'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await _database.permanentlyDeleteTask(task.id);
    await _loadTasks();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Task permanently deleted')));
  }

  Future<void> _emptyTrash() async {
    if (_deletedTasks.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF171721),
          title: const Text('Empty Trash?'),
          content: const Text(
            'All tasks in Trash will be permanently deleted. '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Empty Trash'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    for (final task in List<Task>.from(_deletedTasks)) {
      await _database.permanentlyDeleteTask(task.id);
    }

    await _loadTasks();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Trash emptied successfully')));
  }

  @override
  void dispose() {
    _database.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completed = _tasks.where((task) => task.isCompleted).length;
    final pending = _tasks.length - completed;
    final displayedTasks = _showTrash ? _deletedTasks : _tasks;

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Tasks',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Organize your work. Stay focused.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_showTrash)
                    FilledButton.icon(
                      onPressed: _addTask,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Task'),
                    ),

                  if (_showTrash && _deletedTasks.isNotEmpty)
                    FilledButton.icon(
                      onPressed: _emptyTrash,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                      ),
                      icon: const Icon(Icons.delete_forever),
                      label: const Text('Empty Trash'),
                    ),

                  const SizedBox(width: 8),

                  IconButton(
                    tooltip: _showTrash ? 'Back to tasks' : 'Open Trash',
                    onPressed: () {
                      setState(() {
                        _showTrash = !_showTrash;
                      });
                    },
                    icon: _showTrash
                        ? const Icon(Icons.arrow_back)
                        : Badge(
                            isLabelVisible: _deletedTasks.isNotEmpty,
                            label: Text('${_deletedTasks.length}'),
                            child: const Icon(Icons.delete_outline, size: 26),
                          ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              _summaryCard('Total tasks', _tasks.length, Colors.purple),
              const SizedBox(width: 12),
              _summaryCard('Pending', pending, Colors.orange),
              const SizedBox(width: 12),
              _summaryCard('Completed', completed, Colors.green),
            ],
          ),
          const SizedBox(height: 28),
          const SizedBox(height: 12),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : displayedTasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.task_alt, size: 55, color: Colors.grey),
                        SizedBox(height: 12),
                        Text(
                          _showTrash ? 'Trash is empty' : 'No tasks yet',
                          style: TextStyle(fontSize: 18),
                        ),
                        SizedBox(height: 6),
                        Text(
                          _showTrash
                              ? 'Deleted tasks will appear here.'
                              : 'Create your first task to get started.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: displayedTasks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final task = displayedTasks[index];
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF171721),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.06),
                          ),
                        ),
                        child: Row(
                          children: [
                            if (!_showTrash) ...[
                              Checkbox(
                                value: task.isCompleted,
                                onChanged: (_) => _toggleTask(task),
                                activeColor: Colors.purple,
                              ),
                              const SizedBox(width: 10),
                            ] else ...[
                              const Icon(
                                Icons.delete_outline,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      decoration: task.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: task.isCompleted
                                          ? Colors.grey
                                          : Colors.white,
                                    ),
                                  ),
                                  if (task.description.isNotEmpty) ...[
                                    const SizedBox(height: 5),
                                    Text(
                                      task.description,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  _priorityLabel(task.priority),
                                ],
                              ),
                            ),
                            if (_showTrash) ...[
                              IconButton(
                                tooltip: 'Restore task',
                                onPressed: () => _restoreTask(task),
                                icon: const Icon(
                                  Icons.restore,
                                  color: Colors.greenAccent,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete permanently',
                                onPressed: () => _permanentlyDeleteTask(task),
                                icon: const Icon(
                                  Icons.delete_forever,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ] else
                              IconButton(
                                tooltip: 'Move to Trash',
                                onPressed: () => _deleteTask(task),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.redAccent,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

Widget _summaryCard(String label, int count, Color color) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF171721),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 10),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _priorityLabel(String priority) {
  final color = switch (priority) {
    'high' => Colors.redAccent,
    'low' => Colors.green,
    _ => Colors.orange,
  };

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      '${priority[0].toUpperCase()}${priority.substring(1)} priority',
      style: TextStyle(color: color, fontSize: 11),
    ),
  );
}
