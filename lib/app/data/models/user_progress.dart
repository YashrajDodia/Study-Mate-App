import 'package:hive/hive.dart';

part 'user_progress.g.dart';

@HiveType(typeId: 1)
class UserProgress {
  @HiveField(0)
  String id;

  @HiveField(1)
  int totalTasksCompleted;

  @HiveField(2)
  int totalStudyMinutes;

  @HiveField(3)
  int currentStreak;

  @HiveField(4)
  int longestStreak;

  @HiveField(5)
  DateTime lastStudyDate;

  @HiveField(6)
  List<String> earnedBadges;

  @HiveField(7)
  Map<String, int> dailyStats; // Date string -> minutes studied

  @HiveField(8)
  Map<String, int> weeklyStats; // Week string -> minutes studied

  @HiveField(9)
  int level;

  @HiveField(10)
  int experiencePoints;

  @HiveField(11)
  DateTime createdAt;

  @HiveField(12)
  DateTime updatedAt;

  UserProgress({
    required this.id,
    this.totalTasksCompleted = 0,
    this.totalStudyMinutes = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    required this.lastStudyDate,
    List<String>? earnedBadges,
    Map<String, int>? dailyStats,
    Map<String, int>? weeklyStats,
    this.level = 1,
    this.experiencePoints = 0,
    required this.createdAt,
    required this.updatedAt,
  })  : earnedBadges = earnedBadges ?? [],
        dailyStats = dailyStats ?? {},
        weeklyStats = weeklyStats ?? {};

  // Calculate level based on experience points
  int calculateLevel() {
    // Level up every 1000 XP
    return (experiencePoints / 1000).floor() + 1;
  }

  // Get XP needed for next level
  int get xpForNextLevel {
    int nextLevel = level + 1;
    return (nextLevel - 1) * 1000;
  }

  // Get current level progress (0.0 to 1.0)
  double get levelProgress {
    int currentLevelXP = (level - 1) * 1000;
    int nextLevelXP = level * 1000;
    int progressXP = experiencePoints - currentLevelXP;
    return progressXP / (nextLevelXP - currentLevelXP);
  }

  // Add study session
  void addStudySession(int minutes) {
    totalStudyMinutes += minutes;
    experiencePoints += minutes * 10; // 10 XP per minute
    level = calculateLevel();
    
    String today = DateTime.now().toIso8601String().split('T')[0];
    dailyStats[today] = (dailyStats[today] ?? 0) + minutes;
    
    // Update weekly stats
    DateTime now = DateTime.now();
    int weekNumber = _getWeekOfYear(now);
    String weekKey = '${now.year}-W$weekNumber';
    weeklyStats[weekKey] = (weeklyStats[weekKey] ?? 0) + minutes;
    
    updateStreak();
    updatedAt = DateTime.now();
  }

  // Complete a task
  void completeTask() {
    totalTasksCompleted++;
    experiencePoints += 50; // Bonus XP for completing a task
    level = calculateLevel();
    
    updateStreak();
    updatedAt = DateTime.now();
  }

  // Update streak calculation
  void updateStreak() {
    DateTime now = DateTime.now();
    String today = now.toIso8601String().split('T')[0];
    String yesterday = now.subtract(const Duration(days: 1)).toIso8601String().split('T')[0];
    
    // Check if user studied today
    if (dailyStats.containsKey(today) && dailyStats[today]! > 0) {
      // Check if this continues a streak
      if (lastStudyDate.toIso8601String().split('T')[0] == yesterday) {
        currentStreak++;
      } else if (lastStudyDate.toIso8601String().split('T')[0] != today) {
        currentStreak = 1; // Start new streak
      }
      
      lastStudyDate = now;
      
      // Update longest streak
      if (currentStreak > longestStreak) {
        longestStreak = currentStreak;
      }
    }
  }

  // Check and award badges
  List<String> checkForNewBadges() {
    List<String> newBadges = [];
    
    // First Task badge
    if (totalTasksCompleted >= 1 && !earnedBadges.contains('first_task')) {
      earnedBadges.add('first_task');
      newBadges.add('first_task');
    }
    
    // Task Master badges
    if (totalTasksCompleted >= 10 && !earnedBadges.contains('task_master_bronze')) {
      earnedBadges.add('task_master_bronze');
      newBadges.add('task_master_bronze');
    }
    
    if (totalTasksCompleted >= 50 && !earnedBadges.contains('task_master_silver')) {
      earnedBadges.add('task_master_silver');
      newBadges.add('task_master_silver');
    }
    
    if (totalTasksCompleted >= 100 && !earnedBadges.contains('task_master_gold')) {
      earnedBadges.add('task_master_gold');
      newBadges.add('task_master_gold');
    }
    
    // Study Time badges
    if (totalStudyMinutes >= 60 && !earnedBadges.contains('first_hour')) {
      earnedBadges.add('first_hour');
      newBadges.add('first_hour');
    }
    
    if (totalStudyMinutes >= 600 && !earnedBadges.contains('ten_hours')) {
      earnedBadges.add('ten_hours');
      newBadges.add('ten_hours');
    }
    
    if (totalStudyMinutes >= 3000 && !earnedBadges.contains('fifty_hours')) {
      earnedBadges.add('fifty_hours');
      newBadges.add('fifty_hours');
    }
    
    // Streak badges
    if (currentStreak >= 3 && !earnedBadges.contains('streak_3')) {
      earnedBadges.add('streak_3');
      newBadges.add('streak_3');
    }
    
    if (currentStreak >= 7 && !earnedBadges.contains('streak_7')) {
      earnedBadges.add('streak_7');
      newBadges.add('streak_7');
    }
    
    if (currentStreak >= 30 && !earnedBadges.contains('streak_30')) {
      earnedBadges.add('streak_30');
      newBadges.add('streak_30');
    }
    
    return newBadges;
  }

  // Get today's study minutes
  int get todayStudyMinutes {
    String today = DateTime.now().toIso8601String().split('T')[0];
    return dailyStats[today] ?? 0;
  }

  // Get this week's study minutes
  int get thisWeekStudyMinutes {
    DateTime now = DateTime.now();
    int weekNumber = _getWeekOfYear(now);
    String weekKey = '${now.year}-W$weekNumber';
    return weeklyStats[weekKey] ?? 0;
  }

  // Get week number of year
  int _getWeekOfYear(DateTime date) {
    int dayOfYear = int.parse(date.difference(DateTime(date.year, 1, 1)).inDays.toString()) + 1;
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }

  // Get motivational message based on progress
  String getMotivationalMessage() {
    if (currentStreak >= 7) {
      return "Amazing! You're on fire with a ${currentStreak}-day streak! 🔥";
    } else if (todayStudyMinutes >= 120) {
      return "Fantastic focus today! You've studied for ${(todayStudyMinutes / 60).toStringAsFixed(1)} hours! ⭐";
    } else if (totalTasksCompleted >= 10) {
      return "Task master! You've completed $totalTasksCompleted tasks. Keep it up! 🎯";
    } else if (level >= 5) {
      return "Level $level achieved! You're becoming a study legend! 🚀";
    } else {
      return "Every study session counts! Keep building your streak! 💪";
    }
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'totalTasksCompleted': totalTasksCompleted,
      'totalStudyMinutes': totalStudyMinutes,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastStudyDate': lastStudyDate.toIso8601String(),
      'earnedBadges': earnedBadges,
      'dailyStats': dailyStats,
      'weeklyStats': weeklyStats,
      'level': level,
      'experiencePoints': experiencePoints,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create from JSON
  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress(
      id: json['id'],
      totalTasksCompleted: json['totalTasksCompleted'] ?? 0,
      totalStudyMinutes: json['totalStudyMinutes'] ?? 0,
      currentStreak: json['currentStreak'] ?? 0,
      longestStreak: json['longestStreak'] ?? 0,
      lastStudyDate: DateTime.parse(json['lastStudyDate']),
      earnedBadges: List<String>.from(json['earnedBadges'] ?? []),
      dailyStats: Map<String, int>.from(json['dailyStats'] ?? {}),
      weeklyStats: Map<String, int>.from(json['weeklyStats'] ?? {}),
      level: json['level'] ?? 1,
      experiencePoints: json['experiencePoints'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  // Copy with method
  UserProgress copyWith({
    String? id,
    int? totalTasksCompleted,
    int? totalStudyMinutes,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastStudyDate,
    List<String>? earnedBadges,
    Map<String, int>? dailyStats,
    Map<String, int>? weeklyStats,
    int? level,
    int? experiencePoints,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProgress(
      id: id ?? this.id,
      totalTasksCompleted: totalTasksCompleted ?? this.totalTasksCompleted,
      totalStudyMinutes: totalStudyMinutes ?? this.totalStudyMinutes,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      earnedBadges: earnedBadges ?? List.from(this.earnedBadges),
      dailyStats: dailyStats ?? Map.from(this.dailyStats),
      weeklyStats: weeklyStats ?? Map.from(this.weeklyStats),
      level: level ?? this.level,
      experiencePoints: experiencePoints ?? this.experiencePoints,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'UserProgress(level: $level, tasks: $totalTasksCompleted, streak: $currentStreak, studyTime: ${(totalStudyMinutes / 60).toStringAsFixed(1)}h)';
  }
}