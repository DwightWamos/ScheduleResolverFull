import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:schedule_resolver/screens/recommendation_screen.dart';
import 'package:schedule_resolver/screens/task_input_screen.dart';
import '../providers/schedule_provider.dart';
import '../services/ai_schedule_service.dart';
import '../models/task_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = Provider.of<ScheduleProvider>(context);
    final aiService = Provider.of<AiScheduleService>(context);

    // Create a sorted list of tasks
    final sortedTasks = List<TaskModel>.from(scheduleProvider.tasks);

    // Improved Sorting: Sorts by total minutes (Hour * 60 + Minute)
    sortedTasks.sort((a, b) {
      final aTime = a.startTime.hour * 60 + a.startTime.minute;
      final bTime = b.startTime.hour * 60 + b.startTime.minute;
      return aTime.compareTo(bTime);
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Resolver'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Show recommendation notification if AI has processed it
            if (aiService.currentAnalysis != null)
              Card(
                color: Colors.green.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('Recommendation Ready!!',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RecommendationScreen()),
                        ),
                        child: const Text('View Recommendation'),
                      )
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // Task List
            Expanded(
              child: sortedTasks.isEmpty
                  ? const Center(child: Text('No tasks added yet!'))
                  : ListView.builder(
                itemCount: sortedTasks.length,
                itemBuilder: (context, index) {
                  final task = sortedTasks[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      // FIX: Removed quotes so it shows the actual task title
                      title: Text(
                        task.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      // FIX: Used .format(context) for real-life time (e.g. 9:45 AM)
                      subtitle: Text(
                        "${task.category} | ${task.startTime.format(context)}",
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => scheduleProvider.removeTask(task.id),
                      ),
                    ),
                  );
                },
              ),
            ),

            // AI Resolution Button
            if (sortedTasks.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: aiService.isLoading
                        ? null
                        : () => aiService.analyzeSchedule(scheduleProvider.tasks),
                    child: aiService.isLoading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Text('Resolve Conflicts with AI'),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TaskInputScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}