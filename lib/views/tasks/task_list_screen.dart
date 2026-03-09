import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../viewmodels/task_controller.dart';
import '../../viewmodels/auth_controller.dart';
import '../../constants/app_constants.dart';
import '../widgets/task_tile.dart';
import 'add_task_dialog.dart';

class TaskListScreen extends StatelessWidget {
  final TaskController _taskController = Get.put(TaskController());
  final AuthController _authController = Get.find<AuthController>();

  TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: Obx(() => _taskController.selectedTaskIds.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => _taskController.clearSelection(),
              )
            : const SizedBox.shrink()),
        title: Obx(() => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _taskController.selectedTaskIds.isEmpty
                      ? "My Tasks"
                      : "${_taskController.selectedTaskIds.length} Selected",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                if (_taskController.selectedTaskIds.isEmpty && _authController.user?.email != null)
                  Text(
                    _authController.user!.email!,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
                  ),
              ],
            )),
        actions: [
          Obx(() {
            if (_taskController.selectedTaskIds.isEmpty) {
              return IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  Get.defaultDialog(
                    title: "Logout",
                    middleText: "Are you sure you want to logout?",
                    textConfirm: "Yes",
                    textCancel: "No",
                    confirmTextColor: Colors.white,
                    buttonColor: AppColors.error,
                    onConfirm: () => _authController.signOut(),
                  );
                },
              );
            }
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.select_all),
                  tooltip: "Select All",
                  onPressed: () {
                    for (var task in _taskController.tasks) {
                      if (task.id != null) {
                        _taskController.selectedTaskIds.add(task.id!);
                      }
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.error),
                  tooltip: "Delete Selected",
                  onPressed: () {
                    Get.defaultDialog(
                      title: "Delete Selected",
                      middleText: "Are you sure want to delete task",
                      textConfirm: "Delete",
                      textCancel: "Cancel",
                      confirmTextColor: Colors.white,
                      buttonColor: AppColors.error,
                      onConfirm: () => _taskController.deleteSelectedTasks(),
                    );
                  },
                ),
                const SizedBox(width: 8),
              ],
            );
          }),
        ],
      ),
      body: ScreenTypeLayout.builder(
        mobile: (context) => _buildList(),
        desktop: (context) => Center(child: SizedBox(width: 800, child: _buildList())),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.dialog(AddTaskDialog()),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildList() {
    return Obx(() {
      if (_taskController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (_taskController.tasks.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.task_outlined, size: 64, color: AppColors.textSecondary.withOpacity(0.5)),
              const SizedBox(height: 16),
              const Text("No tasks yet. Add one!", style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _taskController.tasks.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return TaskTile(task: _taskController.tasks[index]);
        },
      );
    });
  }
}
