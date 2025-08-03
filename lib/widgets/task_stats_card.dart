import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskStatsCard extends StatelessWidget {
  final List<Task> tasks;

  const TaskStatsCard({Key? key, required this.tasks}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    int totalTasks = tasks.length;
    int pendingTasks = tasks.where((task) => !task.isCompleted).length;
    int completedTasks = tasks.where((task) => task.isCompleted).length;

    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatColumn('$totalTasks', 'Total', Colors.blue),
            _buildStatColumn('$pendingTasks', 'Pending', Colors.orange),
            _buildStatColumn('$completedTasks', 'Completed', Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String count, String label, Color color) {
    return Column(
      children: [
        Text(
          count,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label),
      ],
    );
  }
}