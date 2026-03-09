import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/task_model.dart';
import '../../viewmodels/task_controller.dart';
import '../../constants/app_constants.dart';
import '../../utils/date_formatter.dart';
import '../tasks/add_task_dialog.dart';

class TaskTile extends StatelessWidget {
  final TaskModel task;
  final TaskController _taskController = Get.find<TaskController>();

  TaskTile({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelected = _taskController.isSelected(task.id ?? "");
      return Container(
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.05) : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: isSelected ? Border.all(color: AppColors.primary, width: 2) : null,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        ),
        child: ListTile(
          onLongPress: () {
            if (task.id != null) {
              _taskController.toggleSelection(task.id!);
            }
          },
          onTap: () {
            if (_taskController.selectedTaskIds.isNotEmpty && task.id != null) {
              _taskController.toggleSelection(task.id!);
            } else {
              Get.toNamed('/task-detail', arguments: task);
            }
          },
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: _taskController.selectedTaskIds.isNotEmpty
              ? Checkbox(
                  value: isSelected,
                  onChanged: (_) => _taskController.toggleSelection(task.id!),
                  activeColor: AppColors.primary,
                )
              : null,
          title: Hero(
            tag: task.id ?? 'task_tile_hero_${task.title}',
            child: Material(
              type: MaterialType.transparency,
              child: Text(
                task.title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                  color: task.isCompleted
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(task.description,
                    style: const TextStyle(color: AppColors.textSecondary)),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateFormatter.formatDate(task.createdAt),
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: task.status == 'Done'
                          ? Colors.green.withOpacity(0.1)
                          : task.status == 'In Progress'
                              ? Colors.orange.withOpacity(0.1)
                              : Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      task.status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: task.status == 'Done'
                            ? Colors.green
                            : task.status == 'In Progress'
                                ? Colors.orange
                                : Colors.blue,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          trailing: _taskController.selectedTaskIds.isNotEmpty
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        task.status == 'Done' ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: task.status == 'Done' ? Colors.green : AppColors.textSecondary,
                      ),
                      onPressed: () => _taskController.toggleTaskStatus(task),
                    ),
                    PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete',
                                style: TextStyle(color: AppColors.error))),
                      ],
                      onSelected: (value) {
                        if (value == 'edit') {
                          Get.dialog(AddTaskDialog(task: task));
                        } else if (value == 'delete') {
                          _taskController.deleteTask(task.id!);
                        }
                      },
                    ),
                  ],
                ),
        ),
      );
    });
  }
}
