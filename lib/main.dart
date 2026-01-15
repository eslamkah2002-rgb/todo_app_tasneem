import 'package:flutter/material.dart';
import 'db/sql_helper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TaskListScreen(),
    );
  }
}

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  List<Map<String, dynamic>> tasks = [];
  bool showCompleted = true;

  void loadTasks() async {
    final data = await SQLHelper.getTasks();
    setState(() {
      tasks = data;
    });
  }

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = showCompleted
        ? tasks
        : tasks.where((t) => t['isComplete'] == 0).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasneem Ahmed'),
        actions: [
          IconButton(
            icon: Icon(
              showCompleted ? Icons.filter_alt : Icons.filter_alt_off,
            ),
            onPressed: () {
              setState(() {
                showCompleted = !showCompleted;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () async {
              await SQLHelper.clearCompleted();
              loadTasks();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TaskFormScreen()),
          );
          loadTasks();
        },
      ),
      body: ListView.builder(
        itemCount: filteredTasks.length,
        itemBuilder: (context, index) {
          final task = filteredTasks[index];

          return Card(
            child: ListTile(
              leading: Icon(
                task['isComplete'] == 1
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color:
                task['isComplete'] == 1 ? Colors.green : Colors.grey,
              ),
              title: Text(
                task['title'],
                style: TextStyle(
                  decoration: task['isComplete'] == 1
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
              subtitle: Text(task['description']),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Checkbox(
                    value: task['isComplete'] == 1,
                    onChanged: (value) async {
                      await SQLHelper.updateStatus(
                        task['id'],
                        value! ? 1 : 0,
                      );
                      loadTasks();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TaskFormScreen(task: task),
                        ),
                      );
                      loadTasks();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Delete Task'),
                          content: const Text(
                              'Are you sure you want to delete this task?'),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () async {
                                await SQLHelper.deleteTask(
                                    task['id']);
                                Navigator.pop(context);
                                loadTasks();
                              },
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class TaskFormScreen extends StatefulWidget {
  final Map<String, dynamic>? task;
  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final titleController = TextEditingController();
  final descController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      titleController.text = widget.task!['title'];
      descController.text = widget.task!['description'];
    }
  }

  void saveTask() async {
    if (widget.task == null) {
      await SQLHelper.insertTask(
        titleController.text,
        descController.text,
      );
    } else {
      await SQLHelper.updateTask(
        widget.task!['id'],
        titleController.text,
        descController.text,
        widget.task!['isComplete'],
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        Text(widget.task == null ? 'Add Task' : 'Edit Task'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration:
              const InputDecoration(labelText: 'Task Title'),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                  labelText: 'Task Description'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveTask,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
