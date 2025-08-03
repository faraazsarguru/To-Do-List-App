import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import '../widgets/add_edit_task_dialog.dart';
import '../widgets/task_stats_card.dart';
import '../widgets/task_list_item.dart';

class TodoListScreen extends StatefulWidget {
  @override
  _TodoListScreenState createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  List<Task> tasks = [];
  List<Task> filteredTasks = [];
  String filter = 'all'; // all, completed, pending

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> loadTasks() async {
    List<Task> loadedTasks = await StorageService.loadTasks();
    setState(() {
      tasks = loadedTasks;
      filterTasks();
    });
  }

  Future<void> saveTasks() async {
    await StorageService.saveTasks(tasks);
  }

  void filterTasks() {
    setState(() {
      if (filter == 'completed') {
        filteredTasks = tasks.where((task) => task.isCompleted).toList();
      } else if (filter == 'pending') {
        filteredTasks = tasks.where((task) => !task.isCompleted).toList();
      } else {
        filteredTasks = List.from(tasks);
      }
    });
  }

  void addTask(String title, String description) {
    Task newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
    );
    setState(() {
      tasks.add(newTask);
      filterTasks();
    });
    saveTasks();
  }

  void editTask(String id, String newTitle, String newDescription) {
    setState(() {
      int index = tasks.indexWhere((task) => task.id == id);
      if (index != -1) {
        tasks[index].title = newTitle;
        tasks[index].description = newDescription;
        filterTasks();
      }
    });
    saveTasks();
  }

  void toggleTaskCompletion(String id) {
    setState(() {
      int index = tasks.indexWhere((task) => task.id == id);
      if (index != -1) {
        tasks[index].isCompleted = !tasks[index].isCompleted;
        filterTasks();
      }
    });
    saveTasks();
  }

  void deleteTask(String id) {
    setState(() {
      tasks.removeWhere((task) => task.id == id);
      filterTasks();
    });
    saveTasks();
  }

  void showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => AddEditTaskDialog(
        onSave: addTask,
      ),
    );
  }

  void showEditTaskDialog(Task task) {
    showDialog(
      context: context,
      builder: (context) => AddEditTaskDialog(
        task: task,
        onSave: (title, description) => editTask(task.id, title, description),
      ),
    );
  }

  void showDeleteConfirmation(Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              deleteTask(task.id);
              Navigator.pop(context);
            },
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('To Do List'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                filter = value;
                filterTasks();
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'all', child: Text('All Tasks')),
              PopupMenuItem(value: 'pending', child: Text('Pending')),
              PopupMenuItem(value: 'completed', child: Text('Completed')),
            ],
            icon: Icon(Icons.filter_list),
          ),
        ],
      ),
      body: Container(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            TaskStatsCard(tasks: tasks),
            SizedBox(height: 16),
            Expanded(
              child: filteredTasks.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                itemCount: filteredTasks.length,
                itemBuilder: (context, index) {
                  Task task = filteredTasks[index];
                  return TaskListItem(
                    task: task,
                    onToggleCompletion: () => toggleTaskCompletion(task.id),
                    onEdit: () => showEditTaskDialog(task),
                    onDelete: () => showDeleteConfirmation(task),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddTaskDialog,
        child: Icon(Icons.add),
        tooltip: 'Add Task',
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 64,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            filter == 'all'
                ? 'No tasks yet!\nTap + to add your first task'
                : filter == 'completed'
                ? 'No completed tasks'
                : 'No pending tasks',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}