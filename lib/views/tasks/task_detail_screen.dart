import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/task_model.dart';
import '../../viewmodels/task_controller.dart';
import '../../constants/app_constants.dart';
import '../../utils/date_formatter.dart';

class TaskDetailScreen extends StatelessWidget {
  final TaskController _taskController = Get.find<TaskController>();
  final TaskModel task = Get.arguments;

  TaskDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RxBool isFullScreen = false.obs;

    return Obx(() {
      final currentTask = _taskController.tasks.firstWhere(
        (t) => t.id == task.id,
        orElse: () => task,
      );

      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: isFullScreen.value
            ? null
            : AppBar(
                title: const Text("Task Details"),
                backgroundColor: Colors.transparent,
                elevation: 0,
                iconTheme: const IconThemeData(color: AppColors.textPrimary),
              ),
        body: GestureDetector(
          onTap: () {
            if (isFullScreen.value) {
              isFullScreen.value = false;
            }
          },
          child: Hero(
            tag: currentTask.id ?? 'task_detail_hero',
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                width: double.infinity,
                height: double.infinity,
                padding: EdgeInsets.all(isFullScreen.value ? 0 : 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(isFullScreen.value ? 0 : 24),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              currentTask.title,
                              style: TextStyle(
                                fontSize: isFullScreen.value ? 32 : 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(isFullScreen.value ? Icons.fullscreen_exit : Icons.fullscreen),
                            onPressed: () => isFullScreen.toggle(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          _buildStatusChip(currentTask),
                          PopupMenuButton<String>(
                            initialValue: currentTask.status,
                            onSelected: (String newStatus) {
                              _taskController.setTaskStatus(currentTask, newStatus);
                            },
                            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                              const PopupMenuItem<String>(
                                value: 'To Do',
                                child: Text('To Do'),
                              ),
                              const PopupMenuItem<String>(
                                value: 'In Progress',
                                child: Text('In Progress'),
                              ),
                              const PopupMenuItem<String>(
                                value: 'Done',
                                child: Text('Done'),
                              ),
                            ],
                            child: const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text("Change Status", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                                  Icon(Icons.arrow_drop_down, color: AppColors.primary),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        "Description",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentTask.description.isEmpty ? "No description provided." : currentTask.description,
                        style: const TextStyle(fontSize: 16, color: AppColors.textPrimary, height: 1.5),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Created on ${DateFormatter.formatDate(currentTask.createdAt)}",
                              style: const TextStyle(color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildStatusChip(TaskModel task) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: task.status == 'Done'
            ? Colors.green.withOpacity(0.1)
            : task.status == 'In Progress'
                ? Colors.orange.withOpacity(0.1)
                : Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        task.status,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: task.status == 'Done'
              ? Colors.green
              : task.status == 'In Progress'
                  ? Colors.orange
                  : Colors.blue,
        ),
      ),
    );
  }
}
