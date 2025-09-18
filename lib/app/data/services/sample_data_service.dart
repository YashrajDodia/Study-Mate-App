import '../models/task.dart';
import '../models/user_progress.dart';
import 'database_service.dart';

class SampleDataService {
  static Future<void> populateWithSampleData() async {
    // Check if we already have tasks
    final existingTasks = await DatabaseService.getAllTasks();
    if (existingTasks.isNotEmpty) {
      return; // Don't add sample data if tasks already exist
    }

    final now = DateTime.now();

    // Create sample tasks
    final sampleTasks = [
      Task(
        id: 'task_1',
        title: 'Complete Flutter Assignment',
        description: 'Finish the mobile app development assignment for university',
        dueDate: now.add(const Duration(days: 2)),
        pomodoroGoal: 6,
        pomodoroDuration: 25,
        priority: 'high',
        category: 'Assignment',
        createdAt: now.subtract(const Duration(days: 3)),
        pomodorosCompleted: 2,
      ),
      Task(
        id: 'task_2',
        title: 'Study Data Structures',
        description: 'Review linked lists, stacks, and queues for upcoming exam',
        dueDate: now.add(const Duration(hours: 8)),
        pomodoroGoal: 4,
        pomodoroDuration: 25,
        priority: 'medium',
        category: 'Study',
        createdAt: now.subtract(const Duration(days: 2)),
        pomodorosCompleted: 4,
        isCompleted: true,
        completedAt: now.subtract(const Duration(hours: 2)),
      ),
      Task(
        id: 'task_3',
        title: 'Read Chapter 5: Algorithms',
        description: 'Read and make notes on sorting algorithms chapter',
        dueDate: now.add(const Duration(days: 5)),
        pomodoroGoal: 3,
        pomodoroDuration: 30,
        priority: 'low',
        category: 'Reading',
        createdAt: now.subtract(const Duration(days: 1)),
        pomodorosCompleted: 0,
      ),
      Task(
        id: 'task_4',
        title: 'Prepare Presentation',
        description: 'Create slides for software engineering project presentation',
        dueDate: now.add(const Duration(days: 1)),
        pomodoroGoal: 5,
        pomodoroDuration: 25,
        priority: 'high',
        category: 'Project',
        createdAt: now.subtract(const Duration(hours: 12)),
        pomodorosCompleted: 1,
      ),
      Task(
        id: 'task_5',
        title: 'Practice Coding Problems',
        description: 'Solve 10 coding problems on arrays and strings',
        dueDate: now.add(const Duration(days: 3)),
        pomodoroGoal: 4,
        pomodoroDuration: 25,
        priority: 'medium',
        category: 'Practice',
        createdAt: now.subtract(const Duration(hours: 6)),
        pomodorosCompleted: 0,
      ),
      Task(
        id: 'task_6',
        title: 'Review Database Concepts',
        description: 'Go through SQL queries and database normalization',
        dueDate: now.subtract(const Duration(hours: 2)), // Overdue task
        pomodoroGoal: 3,
        pomodoroDuration: 25,
        priority: 'high',
        category: 'Study',
        createdAt: now.subtract(const Duration(days: 4)),
        pomodorosCompleted: 1,
      ),
      Task(
        id: 'task_7',
        title: 'Complete Lab Exercise',
        description: 'Finish the network programming lab exercise',
        dueDate: now, // Due today
        pomodoroGoal: 2,
        pomodoroDuration: 25,
        priority: 'medium',
        category: 'Assignment',
        createdAt: now.subtract(const Duration(hours: 18)),
        pomodorosCompleted: 0,
      ),
    ];

    // Save all sample tasks
    for (final task in sampleTasks) {
      await DatabaseService.saveTask(task);
    }

    // Create or update user progress with some sample data
    final userProgress = UserProgress(
      id: 'user_progress_sample',
      totalTasksCompleted: 1,
      totalStudyMinutes: 150, // 2.5 hours
      currentStreak: 3,
      longestStreak: 5,
      lastStudyDate: now.subtract(const Duration(hours: 2)),
      earnedBadges: ['first_task', 'first_hour'],
      dailyStats: {
        now.toIso8601String().split('T')[0]: 50, // Today
        now.subtract(const Duration(days: 1)).toIso8601String().split('T')[0]: 75, // Yesterday
        now.subtract(const Duration(days: 2)).toIso8601String().split('T')[0]: 25, // 2 days ago
      },
      weeklyStats: {
        '${now.year}-W${_getWeekOfYear(now)}': 150,
      },
      level: 2,
      experiencePoints: 1550, // From study time and completed tasks
      createdAt: now.subtract(const Duration(days: 30)),
      updatedAt: now,
    );

    await DatabaseService.saveUserProgress(userProgress);
  }

  static int _getWeekOfYear(DateTime date) {
    int dayOfYear = int.parse(date.difference(DateTime(date.year, 1, 1)).inDays.toString()) + 1;
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }
}