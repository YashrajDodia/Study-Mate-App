import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors - Soft Blue/Purple gradient inspired
  static const Color primary = Color(0xFF6366F1); // Indigo
  static const Color primaryLight = Color(0xFF8B5CF6); // Purple
  static const Color primaryDark = Color(0xFF4F46E5); // Dark Indigo
  
  // Secondary Colors - Complementary tones
  static const Color secondary = Color(0xFF10B981); // Emerald Green
  static const Color secondaryLight = Color(0xFF34D399); // Light Emerald
  static const Color secondaryDark = Color(0xFF059669); // Dark Emerald
  
  // Accent Colors - Motivational and energetic
  static const Color accent = Color(0xFFF59E0B); // Amber
  static const Color accentLight = Color(0xFFFBBF24); // Light Amber
  static const Color accentDark = Color(0xFFD97706); // Dark Amber
  
  // Background Colors
  static const Color background = Color(0xFFF8FAFC); // Soft gray-blue
  static const Color backgroundDark = Color(0xFF0F172A); // Dark navy
  static const Color surface = Color(0xFFF1F5F9); // Light surface
  static const Color surfaceDark = Color(0xFF1E293B); // Dark surface
  
  // Text Colors
  static const Color textDark = Color(0xFF1E293B); // Dark slate
  static const Color textLight = Color(0xFFF8FAFC); // Light
  static const Color textSecondary = Color(0xFF64748B); // Secondary gray
  static const Color textSecondaryDark = Color(0xFF94A3B8); // Dark mode secondary
  
  // Status Colors
  static const Color success = Color(0xFF10B981); // Success green
  static const Color warning = Color(0xFFF59E0B); // Warning amber
  static const Color error = Color(0xFFEF4444); // Error red
  static const Color info = Color(0xFF3B82F6); // Info blue
  
  // Priority Colors
  static const Color priorityHigh = Color(0xFFEF4444); // Red
  static const Color priorityMedium = Color(0xFFF59E0B); // Amber
  static const Color priorityLow = Color(0xFF10B981); // Green
  
  // Study Session Colors
  static const Color focusTime = Color(0xFF6366F1); // Primary
  static const Color breakTime = Color(0xFF10B981); // Green
  static const Color longBreak = Color(0xFF8B5CF6); // Purple
  
  // Progress Colors
  static const Color progressTrack = Color(0xFFE2E8F0); // Light gray
  static const Color progressTrackDark = Color(0xFF334155); // Dark gray
  static const Color progressFill = Color(0xFF6366F1); // Primary
  
  // Card Colors
  static const Color cardLight = Colors.white;
  static const Color cardDark = Color(0xFF1E293B);
  static const Color cardShadowLight = Color(0x1A000000); // Light shadow
  static const Color cardShadowDark = Color(0x40000000); // Dark shadow
  
  // Badge/Level Colors
  static const Color bronze = Color(0xFFCD7F32);
  static const Color silver = Color(0xFFC0C0C0);
  static const Color gold = Color(0xFFFFD700);
  static const Color platinum = Color(0xFFE5E4E2);
  
  // Streaks and Achievements
  static const Color streak = Color(0xFFFF6B35); // Orange-red
  static const Color achievement = Color(0xFFFFD700); // Gold
  static const Color newBadge = Color(0xFF8B5CF6); // Purple
  
  // Pomodoro States
  static const Color pomodoroActive = Color(0xFFEF4444); // Red for active work
  static const Color pomodoroBreak = Color(0xFF10B981); // Green for break
  static const Color pomodoroPaused = Color(0xFFF59E0B); // Amber for paused
  static const Color pomodoroCompleted = Color(0xFF6366F1); // Primary for completed
  
  // Category Colors (for task categorization)
  static const List<Color> categoryColors = [
    Color(0xFF6366F1), // Indigo
    Color(0xFF8B5CF6), // Purple  
    Color(0xFF10B981), // Emerald
    Color(0xFFF59E0B), // Amber
    Color(0xFFEF4444), // Red
    Color(0xFF3B82F6), // Blue
    Color(0xFFEC4899), // Pink
    Color(0xFF84CC16), // Lime
    Color(0xFF06B6D4), // Cyan
    Color(0xFFF97316), // Orange
  ];
  
  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient successGradient = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient warningGradient = LinearGradient(
    colors: [accent, accentLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient darkBackgroundGradient = LinearGradient(
    colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  // Helper methods
  static Color getCategoryColor(int index) {
    return categoryColors[index % categoryColors.length];
  }
  
  static Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return priorityHigh;
      case 'medium':
        return priorityMedium;
      case 'low':
        return priorityLow;
      default:
        return priorityMedium;
    }
  }
  
  static Color getProgressColor(double progress) {
    if (progress >= 0.8) return success;
    if (progress >= 0.5) return warning;
    return error;
  }
  
  static Color getStreakColor(int streakDays) {
    if (streakDays >= 30) return gold;
    if (streakDays >= 7) return silver;
    if (streakDays >= 3) return bronze;
    return textSecondary;
  }
  
  // Semantic color getters for context-aware usage
  static Color get onPrimary => Colors.white;
  static Color get onSecondary => Colors.white;
  static Color get onBackground => textDark;
  static Color get onSurface => textDark;
  static Color get onError => Colors.white;
  
  // Dark mode variants
  static Color get onBackgroundDark => textLight;
  static Color get onSurfaceDark => textLight;
}