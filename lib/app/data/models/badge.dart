class Badge {
  final String id;
  final String name;
  final String description;
  final String iconPath;
  final BadgeType type;
  final int requirement;
  final String color;

  const Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.iconPath,
    required this.type,
    required this.requirement,
    required this.color,
  });

  static const Map<String, Badge> allBadges = {
    'first_task': Badge(
      id: 'first_task',
      name: 'First Steps',
      description: 'Complete your first task',
      iconPath: '🏆',
      type: BadgeType.task,
      requirement: 1,
      color: '#FFD700',
    ),
    'task_master_bronze': Badge(
      id: 'task_master_bronze',
      name: 'Task Master - Bronze',
      description: 'Complete 10 tasks',
      iconPath: '🥉',
      type: BadgeType.task,
      requirement: 10,
      color: '#CD7F32',
    ),
    'task_master_silver': Badge(
      id: 'task_master_silver',
      name: 'Task Master - Silver',
      description: 'Complete 50 tasks',
      iconPath: '🥈',
      type: BadgeType.task,
      requirement: 50,
      color: '#C0C0C0',
    ),
    'task_master_gold': Badge(
      id: 'task_master_gold',
      name: 'Task Master - Gold',
      description: 'Complete 100 tasks',
      iconPath: '🥇',
      type: BadgeType.task,
      requirement: 100,
      color: '#FFD700',
    ),
    'first_hour': Badge(
      id: 'first_hour',
      name: 'Study Beginner',
      description: 'Study for 1 hour total',
      iconPath: '⏰',
      type: BadgeType.studyTime,
      requirement: 60,
      color: '#4CAF50',
    ),
    'ten_hours': Badge(
      id: 'ten_hours',
      name: 'Study Enthusiast',
      description: 'Study for 10 hours total',
      iconPath: '📚',
      type: BadgeType.studyTime,
      requirement: 600,
      color: '#2196F3',
    ),
    'fifty_hours': Badge(
      id: 'fifty_hours',
      name: 'Study Legend',
      description: 'Study for 50 hours total',
      iconPath: '🎓',
      type: BadgeType.studyTime,
      requirement: 3000,
      color: '#9C27B0',
    ),
    'streak_3': Badge(
      id: 'streak_3',
      name: 'Streak Starter',
      description: 'Maintain a 3-day streak',
      iconPath: '🔥',
      type: BadgeType.streak,
      requirement: 3,
      color: '#FF5722',
    ),
    'streak_7': Badge(
      id: 'streak_7',
      name: 'Week Warrior',
      description: 'Maintain a 7-day streak',
      iconPath: '🚀',
      type: BadgeType.streak,
      requirement: 7,
      color: '#FF9800',
    ),
    'streak_30': Badge(
      id: 'streak_30',
      name: 'Consistency King',
      description: 'Maintain a 30-day streak',
      iconPath: '👑',
      type: BadgeType.streak,
      requirement: 30,
      color: '#E91E63',
    ),
  };

  static Badge? getBadgeById(String id) {
    return allBadges[id];
  }

  static List<Badge> getBadgesByType(BadgeType type) {
    return allBadges.values.where((badge) => badge.type == type).toList();
  }

  static List<Badge> getEarnedBadges(List<String> earnedBadgeIds) {
    return earnedBadgeIds
        .map((id) => getBadgeById(id))
        .where((badge) => badge != null)
        .cast<Badge>()
        .toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'iconPath': iconPath,
      'type': type.toString(),
      'requirement': requirement,
      'color': color,
    };
  }

  @override
  String toString() {
    return 'Badge(id: $id, name: $name, requirement: $requirement)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Badge && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

enum BadgeType {
  task,
  studyTime,
  streak,
  special,
}