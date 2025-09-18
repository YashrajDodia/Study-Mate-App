import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/task.dart';
import '../controllers/task_controller.dart';
import '../../pomodoro/controllers/pomodoro_controller.dart';

class TaskDetailsView extends StatelessWidget {
  const TaskDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final Task initialTask = Get.arguments as Task;
    final taskController = Get.find<TaskController>();
    final pomodoroController = Get.find<PomodoroController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Task Details',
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
        // actions: [
        //   IconButton(
        //     icon: const Icon(Icons.edit, color: AppColors.primary),
        //     onPressed: () => _editTask(task),
        //   ),
        //   IconButton(
        //     icon: const Icon(Icons.delete_outline, color: AppColors.error),
        //     onPressed: () => _showDeleteConfirmation(task, taskController),
        //   ),
        // ],
      ),
      body: Obx(() {
        // Get the current task from the controller to ensure reactivity
        final currentTask = taskController.allTasks
            .firstWhereOrNull((task) => task.id == initialTask.id);
        
        // If task is not found (deleted), navigate back
        if (currentTask == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Get.back();
          });
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Task Header Card
              _buildHeaderCard(currentTask),

              const SizedBox(height: 16),

              // Progress Card
              _buildProgressCard(currentTask),

              const SizedBox(height: 16),

              // Details Card
              _buildDetailsCard(currentTask),

              const SizedBox(height: 16),

              // Actions Card
              _buildActionsCard(currentTask, taskController, pomodoroController),

              const SizedBox(height: 20),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeaderCard(Task task) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Completion Status
              GestureDetector(
                onTap: () {
                  final taskController = Get.find<TaskController>();
                  taskController.toggleTaskCompletion(task.id);
                },
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: task.isCompleted 
                        ? AppColors.success 
                        : Colors.transparent,
                    border: Border.all(
                      color: task.isCompleted 
                          ? AppColors.success 
                          : AppColors.textSecondary,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: task.isCompleted
                      ? const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 18,
                        )
                      : null,
                ),
              ),

              const SizedBox(width: 16),

              // Title and Status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: task.isCompleted 
                            ? AppColors.textSecondary 
                            : AppColors.textDark,
                        decoration: task.isCompleted 
                            ? TextDecoration.lineThrough 
                            : null,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Priority
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.getPriorityColor(task.priority).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: AppColors.getPriorityColor(task.priority),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                task.priority.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.getPriorityColor(task.priority),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (task.category != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              task.category!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Overdue indicator
              if (task.isOverdue && !task.isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'OVERDUE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.error,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(Task task) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Progress',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          size: 20,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Pomodoros: ${task.pomodorosCompleted}/${task.pomodoroGoal}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: task.completionPercentage,
                      backgroundColor: AppColors.progressTrack,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.getProgressColor(task.completionPercentage),
                      ),
                      borderRadius: BorderRadius.circular(4),
                      minHeight: 8,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(task.completionPercentage * 100).toInt()}% Complete',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Center(
                      child: Text(
                        '${task.totalStudyTime}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Minutes',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(Task task) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),

          // Description
          if (task.description.isNotEmpty) ...[
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              task.description,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textDark,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Due Date
          _buildDetailItem(
            icon: Icons.schedule,
            label: 'Due Date',
            value: DateFormat('MMM dd, yyyy at hh:mm a').format(task.dueDate),
            color: task.isOverdue ? AppColors.error : AppColors.textSecondary,
          ),

          const SizedBox(height: 12),

          // Created Date
          _buildDetailItem(
            icon: Icons.calendar_today,
            label: 'Created',
            value: DateFormat('MMM dd, yyyy').format(task.createdAt),
          ),

          if (task.completedAt != null) ...[
            const SizedBox(height: 12),
            _buildDetailItem(
              icon: Icons.check_circle,
              label: 'Completed',
              value: DateFormat('MMM dd, yyyy at hh:mm a').format(task.completedAt!),
              color: AppColors.success,
            ),
          ],

          const SizedBox(height: 12),

          // Pomodoro Duration
          _buildDetailItem(
            icon: Icons.timer,
            label: 'Pomodoro Duration',
            value: '${task.pomodoroDuration} minutes',
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    Color? color,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: color ?? AppColors.textSecondary,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color ?? AppColors.textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildActionsCard(Task task, TaskController taskController, PomodoroController pomodoroController) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),

          // Start Focus Button
          if (!task.isCompleted) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _startPomodoroForTask(task, pomodoroController),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start Focus Session'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Toggle Completion Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => taskController.toggleTaskCompletion(task.id),
              icon: Icon(
                task.isCompleted ? Icons.undo : Icons.check,
              ),
              label: Text(
                task.isCompleted ? 'Mark as Pending' : 'Mark as Completed',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: task.isCompleted ? AppColors.warning : AppColors.success,
                side: BorderSide(
                  color: task.isCompleted ? AppColors.warning : AppColors.success,
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _startPomodoroForTask(Task task, PomodoroController pomodoroController) {
    pomodoroController.setCurrentTask(task);
    pomodoroController.startTimer();
    
    // Navigate directly to the Focus Session screen
    Get.toNamed('/pomodoro');
    
    // Show brief success message
    Get.snackbar(
      'Focus Session Started! 🎯',
      'Timer started for "${task.title}" (${task.pomodoroDuration} minutes)',
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      snackPosition: SnackPosition.TOP,
      icon: const Icon(Icons.timer, color: Colors.white),
    );
  }

  void _editTask(Task task) {
    Get.snackbar(
      'Coming Soon',
      'Task editing will be available soon!',
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
    );
  }

  void _showDeleteConfirmation(Task task, TaskController taskController) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              taskController.deleteTask(task.id);
              Get.back(); // Close dialog
              Get.back(); // Close task details
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}