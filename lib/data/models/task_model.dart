class TaskModel {
  String? id;
  String title;
  String description;
  bool isCompleted;
  String status;
  DateTime createdAt;
  String userId;

  TaskModel({
    this.id,
    required this.title,
    this.description = "",
    this.isCompleted = false,
    this.status = 'In Progress',
    required this.createdAt,
    required this.userId,
  });

  factory TaskModel.fromJson(String id, Map<String, dynamic> json) {
    bool completed = json['isCompleted'] ?? false;
    return TaskModel(
      id: id,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      isCompleted: completed,
      status: json['status'] ?? (completed ? 'Done' : 'In Progress'),
      createdAt: DateTime.parse(json['createdAt']),
      userId: json['userId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'userId': userId,
    };
  }
}
