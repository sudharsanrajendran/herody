import 'package:get/get.dart';
import '../data/models/task_model.dart';
import '../data/providers/task_provider.dart';
import 'auth_controller.dart';

class TaskController extends GetxController {
  final TaskProvider _taskProvider = TaskProvider();
  final AuthController _authController = Get.find<AuthController>();

  var tasks = <TaskModel>[].obs;
  var isLoading = false.obs;
  var selectedTaskIds = <String>{}.obs;

  bool isSelected(String id) => selectedTaskIds.contains(id);

  void toggleSelection(String id) {
    if (selectedTaskIds.contains(id)) {
      selectedTaskIds.remove(id);
    } else {
      selectedTaskIds.add(id);
    }
  }

  void clearSelection() {
    selectedTaskIds.clear();
  }

  Future<void> deleteSelectedTasks() async {
    if (selectedTaskIds.isEmpty) return;
    Get.back(); // Close the confirmation dialog
    isLoading.value = true;
    try {
      for (String id in selectedTaskIds) {
        await _taskProvider.deleteTask(id);
      }
      tasks.removeWhere((t) => t.id != null && selectedTaskIds.contains(t.id));
      clearSelection();
      Get.snackbar("Success", "Selected tasks deleted successfully");
    } catch (e) {
      Get.snackbar("Error", "Failed to delete selected tasks: $e");
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onInit() {
    fetchTasks();
    super.onInit();
  }

  Future<void> fetchTasks() async {
    if (_authController.user == null) return;
    isLoading.value = true;
    try {
      var fetchedTasks = await _taskProvider.getTasks(_authController.user!.uid);
      tasks.assignAll(fetchedTasks);
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch tasks: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addTask(String title, String description) async {
    if (_authController.user == null) return;
    var newTask = TaskModel(
      title: title,
      description: description,
      createdAt: DateTime.now(),
      userId: _authController.user!.uid,
    );

    try {
      String id = await _taskProvider.addTask(newTask);
      newTask.id = id;
      tasks.add(newTask);
      Get.back();
    } catch (e) {
      print("TaskController.addTask error: $e");
      Get.snackbar("Error", "Failed to add task: $e");
    }
  }

  Future<void> toggleTaskStatus(TaskModel task) async {
    final oldStatus = task.status;
    final oldCompleted = task.isCompleted;
    
    task.status = task.status == 'Done' ? 'In Progress' : 'Done';
    task.isCompleted = task.status == 'Done';
    try {
      await _taskProvider.updateTask(task);
      tasks.refresh();
    } catch (e) {
      task.status = oldStatus;
      task.isCompleted = oldCompleted;
      Get.snackbar("Error", "Failed to update task: $e");
    }
  }

  Future<void> setTaskStatus(TaskModel task, String newStatus) async {
    final oldStatus = task.status;
    final oldCompleted = task.isCompleted;

    task.status = newStatus;
    task.isCompleted = newStatus == 'Done';
    try {
      await _taskProvider.updateTask(task);
      tasks.refresh();
    } catch (e) {
      task.status = oldStatus;
      task.isCompleted = oldCompleted;
      Get.snackbar("Error", "Failed to update task: $e");
    }
  }

  Future<void> updateTask(TaskModel task, String newTitle, String newDescription) async {
    task.title = newTitle;
    task.description = newDescription;
    try {
      await _taskProvider.updateTask(task);
      tasks.refresh();
      Get.back();
    } catch (e) {
      Get.snackbar("Error", "Failed to update task: $e");
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _taskProvider.deleteTask(taskId);
      tasks.removeWhere((t) => t.id == taskId);
    } catch (e) {
      Get.snackbar("Error", "Failed to delete task: $e");
    }
  }
}
