import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';
import '../models/user_progress.dart';

class DatabaseService {
  static const String tasksBoxName = 'tasks';
  static const String progressBoxName = 'user_progress';
  static const String settingsBoxName = 'settings';

  static late Box<Task> _tasksBox;
  static late Box<UserProgress> _progressBox;
  static late Box _settingsBox;

  // Initialize Hive database
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(UserProgressAdapter());
    }

    // Open boxes
    _tasksBox = await Hive.openBox<Task>(tasksBoxName);
    _progressBox = await Hive.openBox<UserProgress>(progressBoxName);
    _settingsBox = await Hive.openBox(settingsBoxName);
  }

  // Task operations
  static Future<List<Task>> getAllTasks() async {
    return _tasksBox.values.toList();
  }

  static Future<Task?> getTask(String id) async {
    return _tasksBox.get(id);
  }

  static Future<void> saveTask(Task task) async {
    await _tasksBox.put(task.id, task);
  }

  static Future<void> deleteTask(String id) async {
    await _tasksBox.delete(id);
  }

  static Future<void> updateTask(Task task) async {
    await _tasksBox.put(task.id, task);
  }

  // Get tasks by various criteria
  static Future<List<Task>> getTasksByStatus(bool isCompleted) async {
    final allTasks = await getAllTasks();
    return allTasks.where((task) => task.isCompleted == isCompleted).toList();
  }

  static Future<List<Task>> getTasksByPriority(String priority) async {
    final allTasks = await getAllTasks();
    return allTasks.where((task) => task.priority == priority).toList();
  }

  static Future<List<Task>> getOverdueTasks() async {
    final allTasks = await getAllTasks();
    return allTasks.where((task) => task.isOverdue).toList();
  }

  static Future<List<Task>> getTodaysTasks() async {
    final allTasks = await getAllTasks();
    final today = DateTime.now();
    return allTasks.where((task) {
      return task.dueDate.year == today.year &&
          task.dueDate.month == today.month &&
          task.dueDate.day == today.day;
    }).toList();
  }

  static Future<List<Task>> getTasksForDateRange(DateTime start, DateTime end) async {
    final allTasks = await getAllTasks();
    return allTasks.where((task) {
      return task.dueDate.isAfter(start.subtract(const Duration(days: 1))) &&
          task.dueDate.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  // User Progress operations
  static Future<UserProgress?> getUserProgress() async {
    final progressList = _progressBox.values.toList();
    return progressList.isNotEmpty ? progressList.first : null;
  }

  static Future<void> saveUserProgress(UserProgress progress) async {
    await _progressBox.clear(); // Keep only one user progress record
    await _progressBox.put(progress.id, progress);
  }

  static Future<UserProgress> getOrCreateUserProgress() async {
    UserProgress? progress = await getUserProgress();
    if (progress == null) {
      final now = DateTime.now();
      progress = UserProgress(
        id: 'user_progress_${now.millisecondsSinceEpoch}',
        lastStudyDate: now,
        createdAt: now,
        updatedAt: now,
      );
      await saveUserProgress(progress);
    }
    return progress;
  }

  // Settings operations
  static Future<T?> getSetting<T>(String key) async {
    return _settingsBox.get(key);
  }

  static Future<void> saveSetting<T>(String key, T value) async {
    await _settingsBox.put(key, value);
  }

  static Future<void> deleteSetting(String key) async {
    await _settingsBox.delete(key);
  }

  // Theme settings
  static Future<bool> isDarkMode() async {
    return await getSetting<bool>('dark_mode') ?? false;
  }

  static Future<void> setDarkMode(bool isDark) async {
    await saveSetting('dark_mode', isDark);
  }

  // Pomodoro settings
  static Future<int> getDefaultPomodoroDuration() async {
    return await getSetting<int>('default_pomodoro_duration') ?? 25;
  }

  static Future<void> setDefaultPomodoroDuration(int minutes) async {
    await saveSetting('default_pomodoro_duration', minutes);
  }

  static Future<int> getDefaultBreakDuration() async {
    return await getSetting<int>('default_break_duration') ?? 5;
  }

  static Future<void> setDefaultBreakDuration(int minutes) async {
    await saveSetting('default_break_duration', minutes);
  }

  static Future<int> getDefaultLongBreakDuration() async {
    return await getSetting<int>('default_long_break_duration') ?? 15;
  }

  static Future<void> setDefaultLongBreakDuration(int minutes) async {
    await saveSetting('default_long_break_duration', minutes);
  }

  // Notification settings
  static Future<bool> areNotificationsEnabled() async {
    return await getSetting<bool>('notifications_enabled') ?? true;
  }

  static Future<void> setNotificationsEnabled(bool enabled) async {
    await saveSetting('notifications_enabled', enabled);
  }

  // Data management
  static Future<void> clearAllData() async {
    await _tasksBox.clear();
    await _progressBox.clear();
    await _settingsBox.clear();
  }

  static Future<Map<String, dynamic>> exportData() async {
    final tasks = await getAllTasks();
    final progress = await getUserProgress();
    final settings = _settingsBox.toMap();

    return {
      'tasks': tasks.map((task) => task.toJson()).toList(),
      'user_progress': progress?.toJson(),
      'settings': settings,
      'export_date': DateTime.now().toIso8601String(),
      'version': '1.0.0',
    };
  }

  static Future<void> importData(Map<String, dynamic> data) async {
    try {
      // Import tasks
      if (data['tasks'] != null) {
        await _tasksBox.clear();
        final tasksList = data['tasks'] as List;
        for (final taskJson in tasksList) {
          final task = Task.fromJson(taskJson);
          await saveTask(task);
        }
      }

      // Import user progress
      if (data['user_progress'] != null) {
        final progress = UserProgress.fromJson(data['user_progress']);
        await saveUserProgress(progress);
      }

      // Import settings
      if (data['settings'] != null) {
        await _settingsBox.clear();
        final settingsMap = data['settings'] as Map;
        for (final entry in settingsMap.entries) {
          await saveSetting(entry.key, entry.value);
        }
      }
    } catch (e) {
      throw Exception('Failed to import data: $e');
    }
  }

  // Statistics
  static Future<Map<String, dynamic>> getStatistics() async {
    final tasks = await getAllTasks();
    final completedTasks = tasks.where((task) => task.isCompleted).toList();
    final pendingTasks = tasks.where((task) => !task.isCompleted).toList();
    final overdueTasks = tasks.where((task) => task.isOverdue).toList();
    final progress = await getUserProgress();

    return {
      'total_tasks': tasks.length,
      'completed_tasks': completedTasks.length,
      'pending_tasks': pendingTasks.length,
      'overdue_tasks': overdueTasks.length,
      'completion_rate': tasks.isNotEmpty ? (completedTasks.length / tasks.length) : 0.0,
      'total_study_time': progress?.totalStudyMinutes ?? 0,
      'current_streak': progress?.currentStreak ?? 0,
      'longest_streak': progress?.longestStreak ?? 0,
      'level': progress?.level ?? 1,
      'experience_points': progress?.experiencePoints ?? 0,
      'earned_badges_count': progress?.earnedBadges.length ?? 0,
    };
  }

  // Close database
  static Future<void> close() async {
    await _tasksBox.close();
    await _progressBox.close();
    await _settingsBox.close();
  }

  // Check if database is ready
  static bool get isReady {
    return _tasksBox.isOpen && _progressBox.isOpen && _settingsBox.isOpen;
  }
}