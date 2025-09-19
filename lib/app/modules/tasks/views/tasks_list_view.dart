import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/notification_service.dart';
import '../controllers/task_controller.dart';
import '../../pomodoro/controllers/pomodoro_controller.dart';
import '../../../global_widgets/task_card.dart';

class TasksListView extends StatefulWidget {
  const TasksListView({super.key});

  @override
  State<TasksListView> createState() => _TasksListViewState();
}

class _TasksListViewState extends State<TasksListView> {
  final _searchController = TextEditingController();
  final RxBool _isSearchBarVisible = false.obs;
  final _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskController = Get.find<TaskController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Tasks',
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
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textDark),
            onPressed: () => _showSearchBar(),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list, color: AppColors.textDark),
            onPressed: () => _showFilterBottomSheet(),
          ),
          // Test notification button (remove in production)
          IconButton(
            icon: const Icon(Icons.notifications_active, color: AppColors.primary),
            onPressed: () => _testNotification(),
            tooltip: 'Test Notification',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar (Initially hidden)
          Obx(() => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: _isSearchBarVisible.value ? 80 : 0,
            curve: Curves.easeInOut,
            clipBehavior: Clip.hardEdge,
            decoration: const BoxDecoration(),
            child: _isSearchBarVisible.value
                ? Container(
                    height: 80,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: TextFormField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search tasks...',
                        hintStyle: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(
                            Icons.clear,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            taskController.setSearchQuery('');
                            _isSearchBarVisible.value = false;
                          },
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.surface,
                            width: 1,
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        taskController.setSearchQuery(value);
                      },
                    ),
                  )
                : const SizedBox.shrink(),
          )),

          // Filter Chips
          _buildFilterChips(taskController),

          // Stats Bar
          _buildStatsBar(taskController),

          // Tasks List
          Expanded(
            child: Obx(() {
              if (taskController.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                );
              }

              final tasks = taskController.filteredTasks;

              if (tasks.isEmpty) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).padding.bottom + 20,
                  ),
                  child: _buildEmptyState(taskController),
                );
              }

              return AnimationLimiter(
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    MediaQuery.of(context).padding.bottom + 20,
                  ),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TaskCard(
                              task: task,
                              onTap: () => _showTaskDetails(task),
                              onToggle: () => taskController.toggleTaskCompletion(task.id),
                              onStartPomodoro: () => _startPomodoroForTask(task),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(TaskController taskController) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Obx(() => Row(
              children: [
                _buildFilterChip(
                  label: 'All',
                  isSelected: taskController.selectedFilter.value == 'all',
                  onSelected: () => taskController.setFilter('all'),
                  count: taskController.totalTasks,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Pending',
                  isSelected: taskController.selectedFilter.value == 'pending',
                  onSelected: () => taskController.setFilter('pending'),
                  count: taskController.pendingTasksCount,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Completed',
                  isSelected: taskController.selectedFilter.value == 'completed',
                  onSelected: () => taskController.setFilter('completed'),
                  count: taskController.completedTasksCount,
                  color: AppColors.success,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Overdue',
                  isSelected: taskController.selectedFilter.value == 'overdue',
                  onSelected: () => taskController.setFilter('overdue'),
                  count: taskController.overdueTasksCount,
                  color: AppColors.error,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Today',
                  isSelected: taskController.selectedFilter.value == 'today',
                  onSelected: () => taskController.setFilter('today'),
                  count: taskController.todaysTasks.length,
                  color: AppColors.primary,
                ),
              ],
            )),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onSelected,
    required int count,
    Color? color,
  }) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textDark,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.white.withOpacity(0.3)
                  : (color ?? AppColors.primary).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: isSelected ? Colors.white : (color ?? AppColors.primary),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) => onSelected(),
      backgroundColor: Colors.white,
      selectedColor: color ?? AppColors.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? (color ?? AppColors.primary) : Colors.transparent,
        ),
      ),
    );
  }

  Widget _buildStatsBar(TaskController taskController) {
    return Obx(() => Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Total',
                  '${taskController.totalTasks}',
                  AppColors.primary,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.surface,
              ),
              Expanded(
                child: _buildStatItem(
                  'Completed',
                  '${taskController.completedTasksCount}',
                  AppColors.success,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.surface,
              ),
              Expanded(
                child: _buildStatItem(
                  'Progress',
                  '${(taskController.completionRate * 100).toInt()}%',
                  AppColors.accent,
                ),
              ),
            ],
          ),
        ));
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(TaskController taskController) {
    String title = 'No tasks found';
    String subtitle = 'Add your first task to get started!';
    IconData icon = Icons.task_alt;

    switch (taskController.selectedFilter.value) {
      case 'pending':
        title = 'No pending tasks';
        subtitle = 'Great job! All tasks are completed.';
        icon = Icons.check_circle;
        break;
      case 'completed':
        title = 'No completed tasks';
        subtitle = 'Start working on your tasks!';
        icon = Icons.pending_actions;
        break;
      case 'overdue':
        title = 'No overdue tasks';
        subtitle = 'Excellent! You\'re on top of everything.';
        icon = Icons.schedule;
        break;
      case 'today':
        title = 'No tasks for today';
        subtitle = 'Schedule some tasks for today!';
        icon = Icons.today;
        break;
    }

    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        margin: const EdgeInsets.all(32),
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Icon(
                icon,
                size: 48,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Get.toNamed('/add-task'),
              icon: const Icon(Icons.add),
              label: const Text('Add Task'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSearchBar() {
    setState(() {
      _isSearchBarVisible.value = !_isSearchBarVisible.value;
    });
    
    if (_isSearchBarVisible.value) {
      // Focus the search field when showing the search bar
      Future.delayed(const Duration(milliseconds: 350), () {
        _searchFocusNode.requestFocus();
      });
    } else {
      // Clear search when hiding the search bar
      _searchController.clear();
      Get.find<TaskController>().setSearchQuery('');
    }
  }

  void _showFilterBottomSheet() {
    final taskController = Get.find<TaskController>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.of(context).padding.bottom + 24,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Sort & Filter',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 20),

            // Sort options
            const Text(
              'Sort by',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            Obx(() => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildSortChip('Due Date', 'dueDate', taskController),
                    _buildSortChip('Priority', 'priority', taskController),
                    _buildSortChip('Title', 'title', taskController),
                    _buildSortChip('Progress', 'progress', taskController),
                    _buildSortChip('Created', 'created', taskController),
                  ],
                )),

            const SizedBox(height: 24),

            // Priority filter
            const Text(
              'Priority',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            Obx(() => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildPriorityChip('All', 'all', taskController),
                    _buildPriorityChip('High', 'high', taskController),
                    _buildPriorityChip('Medium', 'medium', taskController),
                    _buildPriorityChip('Low', 'low', taskController),
                  ],
                )),

            const SizedBox(height: 24),

            // Category filter
            if (taskController.categories.isNotEmpty) ...[
              const Text(
                'Category',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              Obx(() => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildCategoryChip('All', 'all', taskController),
                      ...taskController.categories
                          .map((cat) => _buildCategoryChip(cat, cat, taskController)),
                    ],
                  )),
              const SizedBox(height: 24),
            ],

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      taskController.clearFilters();
                      Get.back();
                    },
                    child: const Text('Clear Filters'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortChip(String label, String value, TaskController taskController) {
    final isSelected = taskController.selectedSort.value == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => taskController.setSort(value),
      backgroundColor: Colors.white,
      selectedColor: AppColors.primary.withOpacity(0.2),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.textDark,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildPriorityChip(String label, String value, TaskController taskController) {
    final isSelected = taskController.selectedPriority.value == value;
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != 'all') ...[
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: AppColors.getPriorityColor(value),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) => taskController.setPriorityFilter(value),
      backgroundColor: Colors.white,
      selectedColor: AppColors.primary.withOpacity(0.2),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.textDark,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildCategoryChip(String label, String value, TaskController taskController) {
    final isSelected = taskController.selectedCategory.value == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => taskController.setCategoryFilter(value),
      backgroundColor: Colors.white,
      selectedColor: AppColors.primary.withOpacity(0.2),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.textDark,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  void _showTaskDetails(task) {
    Get.toNamed('/task-details', arguments: task);
  }

  void _startPomodoroForTask(task) {
    final pomodoroController = Get.find<PomodoroController>();
    
    // Set the current task which will configure the timer duration
    pomodoroController.setCurrentTask(task);
    
    // Start the timer immediately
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

  // Test notification method (remove in production)
  void _testNotification() async {
    try {
      await NotificationService().showTestNotification();
      Get.snackbar(
        'Test Notification Sent! 📱',
        'Check your notification panel to see the daily task reminder preview',
        backgroundColor: AppColors.primary,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        snackPosition: SnackPosition.TOP,
        icon: const Icon(Icons.notifications_active, color: Colors.white),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to send test notification: $e',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        snackPosition: SnackPosition.TOP,
        icon: const Icon(Icons.error, color: Colors.white),
      );
    }
  }
}