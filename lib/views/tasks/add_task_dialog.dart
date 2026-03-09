import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../viewmodels/task_controller.dart';
import '../../data/models/task_model.dart';
import '../../constants/app_constants.dart';

class AddTaskDialog extends StatelessWidget {
  final TaskModel? task;
  final TaskController _taskController = Get.find<TaskController>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  AddTaskDialog({super.key, this.task}) {
    if (task != null) {
      _titleController.text = task!.title;
      _descController.text = task!.description;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              task == null ? "Add New Task" : "Edit Task",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: "Title",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Description (Optional)",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                if (task == null) {
                  _taskController.addTask(_titleController.text, _descController.text);
                } else {
                  _taskController.updateTask(task!, _titleController.text, _descController.text);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(task == null ? "Save Task" : "Update Task"),
            ),
          ],
        ),
      ),
    );
  }
}
