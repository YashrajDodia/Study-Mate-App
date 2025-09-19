import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/user_progress.dart';
import '../../tasks/controllers/task_controller.dart';

class ProgressView extends StatelessWidget {
  const ProgressView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Progress Dashboard',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Get.back(),
        ),
      ),
      body: GetBuilder<TaskController>(
        builder: (taskController) {
          final progress = taskController.userProgress;
          
          if (progress == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              children: [
                // Overview Card
                _buildOverviewCard(progress).animate().slideY(duration: 600.ms),
                
                const SizedBox(height: 20),
                
                // Level Progress Card
                _buildLevelProgressCard(progress).animate().slideY(delay: 100.ms, duration: 600.ms),
                
                const SizedBox(height: 20),
                
                // Statistics Grid
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Tasks Completed',
                        '${progress.totalTasksCompleted}',
                        Icons.task_alt,
                        AppColors.success,
                      ).animate().scale(delay: 200.ms, duration: 600.ms),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        'Study Hours',
                        '${(progress.totalStudyMinutes / 60).toStringAsFixed(1)}h',
                        Icons.schedule,
                        AppColors.primary,
                      ).animate().scale(delay: 250.ms, duration: 600.ms),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Current Streak',
                        '${progress.currentStreak} days',
                        Icons.local_fire_department,
                        AppColors.accent,
                      ).animate().scale(delay: 300.ms, duration: 600.ms),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        'Best Streak',
                        '${progress.longestStreak} days',
                        Icons.emoji_events,
                        AppColors.gold,
                      ).animate().scale(delay: 350.ms, duration: 600.ms),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // Weekly Study Chart
                if (progress.dailyStats.isNotEmpty)
                  _buildWeeklyChartCard(progress).animate().slideY(delay: 400.ms, duration: 600.ms),
                
                const SizedBox(height: 20),
                
                // Achievements/Badges Section
                _buildBadgesSection(progress).animate().slideY(delay: 500.ms, duration: 600.ms),
                
                const SizedBox(height: 20),
                
                // Recent Activity (Quick Stats)
                _buildRecentActivityCard(taskController).animate().slideY(delay: 600.ms, duration: 600.ms),
                
                // Safe area padding for mobile navigation bars
                SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewCard(UserProgress progress) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Study Level',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    'Level ${progress.level}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  _getLevelIcon(progress.level),
                  color: AppColors.accent,
                  size: 32,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          Text(
            progress.getMotivationalMessage(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelProgressCard(UserProgress progress) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Level Progress',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          
          const SizedBox(height: 16),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Level ${progress.level}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              Text(
                'Level ${progress.level + 1}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress.levelProgress,
              backgroundColor: AppColors.surface,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 8,
            ),
          ),
          
          const SizedBox(height: 12),
          
          Text(
            '${progress.experiencePoints} / ${progress.xpForNextLevel} XP',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChartCard(UserProgress progress) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Study Time',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          
          const SizedBox(height: 20),
          
          SizedBox(
            height: 200,
            child: _buildWeeklyChart(progress),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart(UserProgress progress) {
    final now = DateTime.now();
    final weekDays = List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      final dateKey = date.toIso8601String().split('T')[0];
      final minutes = progress.dailyStats[dateKey] ?? 0;
      return FlSpot(index.toDouble(), minutes.toDouble());
    });

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                if (value.toInt() >= 0 && value.toInt() < days.length) {
                  return Text(
                    days[value.toInt()],
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: weekDays,
            isCurved: true,
            color: AppColors.primary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primary.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesSection(UserProgress progress) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Achievements',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          
          const SizedBox(height: 16),
          
          if (progress.earnedBadges.isEmpty)
            const Text(
              'Complete your first task to earn your first badge! 🎯',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            )
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: progress.earnedBadges.map((badgeId) {
                return _buildBadgeItem(badgeId);
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildBadgeItem(String badgeId) {
    final badgeInfo = _getBadgeInfo(badgeId);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: badgeInfo['color'].withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeInfo['color'].withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            badgeInfo['icon'],
            color: badgeInfo['color'],
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            badgeInfo['name'],
            style: TextStyle(
              color: badgeInfo['color'],
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivityCard(TaskController taskController) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Stats',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          
          const SizedBox(height: 16),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildQuickStat('Total Tasks', '${taskController.totalTasks}'),
              _buildQuickStat('Completed', '${taskController.completedTasksCount}'),
              _buildQuickStat('Pending', '${taskController.pendingTasksCount}'),
              _buildQuickStat('Overdue', '${taskController.overdueTasksCount}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  IconData _getLevelIcon(int level) {
    if (level >= 20) return Icons.emoji_events; // Trophy
    if (level >= 15) return Icons.star; // Star
    if (level >= 10) return Icons.military_tech; // Medal
    if (level >= 5) return Icons.grade; // Badge
    return Icons.trending_up; // Growth
  }

  Map<String, dynamic> _getBadgeInfo(String badgeId) {
    const badgeMap = {
      'first_task': {
        'name': 'First Steps',
        'icon': Icons.baby_changing_station,
        'color': AppColors.bronze,
      },
      'task_master_bronze': {
        'name': 'Task Master Bronze',
        'icon': Icons.military_tech,
        'color': AppColors.bronze,
      },
      'task_master_silver': {
        'name': 'Task Master Silver',
        'icon': Icons.military_tech,
        'color': AppColors.silver,
      },
      'task_master_gold': {
        'name': 'Task Master Gold',
        'icon': Icons.military_tech,
        'color': AppColors.gold,
      },
      'first_hour': {
        'name': 'First Hour',
        'icon': Icons.access_time,
        'color': AppColors.secondary,
      },
      'ten_hours': {
        'name': 'Study Champion',
        'icon': Icons.schedule,
        'color': AppColors.primary,
      },
      'fifty_hours': {
        'name': 'Study Master',
        'icon': Icons.school,
        'color': AppColors.gold,
      },
      'streak_3': {
        'name': '3-Day Streak',
        'icon': Icons.local_fire_department,
        'color': AppColors.accent,
      },
      'streak_7': {
        'name': 'Week Warrior',
        'icon': Icons.local_fire_department,
        'color': AppColors.accent,
      },
      'streak_30': {
        'name': 'Month Master',
        'icon': Icons.local_fire_department,
        'color': AppColors.gold,
      },
    };

    return badgeMap[badgeId] ?? {
      'name': 'Achievement',
      'icon': Icons.emoji_events,
      'color': AppColors.primary,
    };
  }
}