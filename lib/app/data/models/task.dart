import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
class Task {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  DateTime dueDate;

  @HiveField(4)
  bool isCompleted;

  @HiveField(5)
  int pomodoroGoal;

  @HiveField(6)
  int pomodorosCompleted;

  @HiveField(7)
  int pomodoroDuration; // in minutes

  @HiveField(8)
  DateTime createdAt;

  @HiveField(9)
  DateTime? completedAt;

  @HiveField(10)
  String priority; // 'low', 'medium', 'high'

  @HiveField(11)
  String? category;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    this.isCompleted = false,
    this.pomodoroGoal = 4,
    this.pomodorosCompleted = 0,
    this.pomodoroDuration = 25,
    required this.createdAt,
    this.completedAt,
    this.priority = 'medium',
    this.category,
  });

  // Calculate completion percentage
  double get completionPercentage {
    if (pomodoroGoal == 0) return 0.0;
    return (pomodorosCompleted / pomodoroGoal).clamp(0.0, 1.0);
  }

  // Check if task is overdue
  bool get isOverdue {
    return !isCompleted && DateTime.now().isAfter(dueDate);
  }

  // Get total study time in minutes
  int get totalStudyTime {
    return pomodorosCompleted * pomodoroDuration;
  }

  // Mark task as completed
  void complete() {
    isCompleted = true;
    completedAt = DateTime.now();
  }

  // Add a completed pomodoro
  void addPomodoroSession() {
    pomodorosCompleted++;
    if (pomodorosCompleted >= pomodoroGoal && !isCompleted) {
      complete();
    }
  }

  // Convert to JSON for debugging
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'isCompleted': isCompleted,
      'pomodoroGoal': pomodoroGoal,
      'pomodorosCompleted': pomodorosCompleted,
      'pomodoroDuration': pomodoroDuration,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'priority': priority,
      'category': category,
    };
  }

  // Create from JSON
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      dueDate: DateTime.parse(json['dueDate']),
      isCompleted: json['isCompleted'] ?? false,
      pomodoroGoal: json['pomodoroGoal'] ?? 4,
      pomodorosCompleted: json['pomodorosCompleted'] ?? 0,
      pomodoroDuration: json['pomodoroDuration'] ?? 25,
      createdAt: DateTime.parse(json['createdAt']),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      priority: json['priority'] ?? 'medium',
      category: json['category'],
    );
  }

  // Copy with method for updates
  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
    int? pomodoroGoal,
    int? pomodorosCompleted,
    int? pomodoroDuration,
    DateTime? createdAt,
    DateTime? completedAt,
    String? priority,
    String? category,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      pomodoroGoal: pomodoroGoal ?? this.pomodoroGoal,
      pomodorosCompleted: pomodorosCompleted ?? this.pomodorosCompleted,
      pomodoroDuration: pomodoroDuration ?? this.pomodoroDuration,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      priority: priority ?? this.priority,
      category: category ?? this.category,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Task(id: $id, title: $title, isCompleted: $isCompleted, pomodorosCompleted: $pomodorosCompleted/$pomodoroGoal)';
  }
}