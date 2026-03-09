import 'package:get/get.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/signup_screen.dart';
import '../views/tasks/task_list_screen.dart';
import '../views/tasks/task_detail_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String signup = '/signup';
  static const String tasks = '/tasks';
  static const String taskDetail = '/task-detail';

  static List<GetPage> routes = [
    GetPage(name: login, page: () => LoginScreen()),
    GetPage(name: signup, page: () => SignupScreen()),
    GetPage(name: tasks, page: () => TaskListScreen()),
    GetPage(name: taskDetail, page: () => TaskDetailScreen()),
  ];
}
