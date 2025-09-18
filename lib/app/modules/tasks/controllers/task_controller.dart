import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../data/models/task.dart';
import '../../../data/models/user_progress.dart';
import '../../../data/services/database_service.dart';
import '../../../core/services/notification_service.dart';

class TaskController extends GetxController {
  // Observable lists
  final RxList<Task> _allTasks = <Task>[].obs;
  final RxList<Task> _filteredTasks = <Task>[].obs;
  final Rx<UserProgress?> _userProgress = Rx<UserProgress?>(null);

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isCreatingTask = false.obs;
  final RxBool isUpdatingTask = false.obs;

  // Filter and sort options
  final RxString selectedFilter = 'all'.obs;
  final RxString selectedSort = 'dueDate'.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedPriority = 'all'.obs;
  final RxString selectedCategory = 'all'.obs;

  // Getters
  List<Task> get allTasks => _allTasks;
  List<Task> get filteredTasks => _filteredTasks;
  UserProgress? get userProgress => _userProgress.value;

  // Computed properties
  List<Task> get pendingTasks => _allTasks.where((task) => !task.isCompleted).toList();
  List<Task> get completedTasks => _allTasks.where((task) => task.isCompleted).toList();
  List<Task> get overdueTasks => _allTasks.where((task) => task.isOverdue).toList();
  List<Task> get todaysTasks {
    final today = DateTime.now();
    return _allTasks.where((task) {
      return task.dueDate.year == today.year &&
          task.dueDate.month == today.month &&
          task.dueDate.day == today.day;
    }).toList();
  }

  int get totalTasks => _allTasks.length;
  int get completedTasksCount => completedTasks.length;
  int get pendingTasksCount => pendingTasks.length;
  int get overdueTasksCount => overdueTasks.length;

  double get completionRate {
    if (_allTasks.isEmpty) return 0.0;
    return completedTasksCount / totalTasks;
  }

  // Categories
  List<String> get categories {
    final cats = _allTasks
        .where((task) => task.category != null && task.category!.isNotEmpty)
        .map((task) => task.category!)
        .toSet()
        .toList();
    cats.sort();
    return cats;
  }

  @override
  void onInit() {
    super.onInit();
    _initializeData();
    _setupFiltering();
  }

  Future<void> _initializeData() async {
    isLoading.value = true;
    try {
      await loadTasks();
      await loadUserProgress();
    } catch (e) {
      _showErrorSnackbar('Failed to load data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _setupFiltering() {
    // Listen to filter changes and update filtered tasks
    ever(selectedFilter, (_) => _applyFilters());
    ever(selectedSort, (_) => _applyFilters());
    ever(searchQuery, (_) => _applyFilters());
    ever(selectedPriority, (_) => _applyFilters());
    ever(selectedCategory, (_) => _applyFilters());
    ever(_allTasks, (_) => _applyFilters());
  }

  // CRUD Operations
  Future<void> loadTasks() async {
    try {
      final tasks = await DatabaseService.getAllTasks();
      _allTasks.value = tasks;
    } catch (e) {
      _showErrorSnackbar('Failed to load tasks: $e');
    }
  }

  Future<void> loadUserProgress() async {
    try {
      final progress = await DatabaseService.getOrCreateUserProgress();
      _userProgress.value = progress;
    } catch (e) {
      _showErrorSnackbar('Failed to load user progress: $e');
    }
  }

  Future<bool> createTask({
    required String title,
    required String description,
    required DateTime dueDate,
    int pomodoroGoal = 4,
    int pomodoroDuration = 25,
    String priority = 'medium',
    String? category,
  }) async {
    if (title.trim().isEmpty) {
      _showErrorSnackbar('Task title cannot be empty');
      return false;
    }

    isCreatingTask.value = true;
    try {
      final task = Task(
        id: 'task_${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        description: description.trim(),
        dueDate: dueDate,
        pomodoroGoal: pomodoroGoal,
        pomodoroDuration: pomodoroDuration,
        priority: priority,
        category: category?.trim().isEmpty == true ? null : category?.trim(),
        createdAt: DateTime.now(),
      );

      await DatabaseService.saveTask(task);
      _allTasks.add(task);
      
      // Reschedule notifications to update the daily reminder message
      _rescheduleNotifications();
      
      Get.back(); // Close create dialog
      _showSuccessSnackbar('Task created successfully!');
      return true;
    } catch (e) {
      _showErrorSnackbar('Failed to create task: $e');
      return false;
    } finally {
      isCreatingTask.value = false;
    }
  }

  Future<bool> updateTask(Task updatedTask) async {
    isUpdatingTask.value = true;
    try {
      await DatabaseService.updateTask(updatedTask);
      
      final index = _allTasks.indexWhere((task) => task.id == updatedTask.id);
      if (index != -1) {
        _allTasks[index] = updatedTask;
      }
      
      // Reschedule notifications to update the daily reminder message
      _rescheduleNotifications();
      
      _showSuccessSnackbar('Task updated successfully!');
      return true;
    } catch (e) {
      _showErrorSnackbar('Failed to update task: $e');
      return false;
    } finally {
      isUpdatingTask.value = false;
    }
  }

  Future<bool> deleteTask(String taskId) async {
    try {
      await DatabaseService.deleteTask(taskId);
      _allTasks.removeWhere((task) => task.id == taskId);
      
      // Reschedule notifications to update the daily reminder message
      _rescheduleNotifications();
      
      _showSuccessSnackbar('Task deleted successfully!');
      return true;
    } catch (e) {
      _showErrorSnackbar('Failed to delete task: $e');
      return false;
    }
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    final taskIndex = _allTasks.indexWhere((task) => task.id == taskId);
    if (taskIndex == -1) return;

    final task = _allTasks[taskIndex];
    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      completedAt: !task.isCompleted ? DateTime.now() : null,
    );

    if (await updateTask(updatedTask)) {
      // Update user progress if task was completed
      if (!task.isCompleted && updatedTask.isCompleted) {
        await _updateUserProgressForTaskCompletion();
      }
    }
  }

  Future<void> addPomodoroSession(String taskId) async {
    final taskIndex = _allTasks.indexWhere((task) => task.id == taskId);
    if (taskIndex == -1) return;

    final task = _allTasks[taskIndex];
    final updatedTask = task.copyWith(
      pomodorosCompleted: task.pomodorosCompleted + 1,
      isCompleted: task.pomodorosCompleted + 1 >= task.pomodoroGoal ? true : task.isCompleted,
      completedAt: task.pomodorosCompleted + 1 >= task.pomodoroGoal && !task.isCompleted 
          ? DateTime.now() 
          : task.completedAt,
    );

    if (await updateTask(updatedTask)) {
      // Update user progress
      await _updateUserProgressForStudySession(task.pomodoroDuration);
      
      // Check if task was completed
      if (!task.isCompleted && updatedTask.isCompleted) {
        await _updateUserProgressForTaskCompletion();
      }
    }
  }

  Future<void> _updateUserProgressForTaskCompletion() async {
    if (_userProgress.value == null) return;

    final updatedProgress = _userProgress.value!.copyWith();
    updatedProgress.completeTask();
    
    final newBadges = updatedProgress.checkForNewBadges();
    
    await DatabaseService.saveUserProgress(updatedProgress);
    _userProgress.value = updatedProgress;
    refreshProgress(); // Trigger UI update

    if (newBadges.isNotEmpty) {
      _showBadgeEarnedDialog(newBadges);
    }
  }

  Future<void> _updateUserProgressForStudySession(int minutes) async {
    if (_userProgress.value == null) return;

    final updatedProgress = _userProgress.value!.copyWith();
    updatedProgress.addStudySession(minutes);
    
    final newBadges = updatedProgress.checkForNewBadges();
    
    await DatabaseService.saveUserProgress(updatedProgress);
    _userProgress.value = updatedProgress;
    refreshProgress(); // Trigger UI update

    if (newBadges.isNotEmpty) {
      _showBadgeEarnedDialog(newBadges);
    }
  }

  // Filtering and Sorting
  void _applyFilters() {
    List<Task> filtered = List.from(_allTasks);

    // Apply text search
    if (searchQuery.value.trim().isNotEmpty) {
      final query = searchQuery.value.trim().toLowerCase();
      filtered = filtered.where((task) {
        return task.title.toLowerCase().contains(query) ||
            task.description.toLowerCase().contains(query);
      }).toList();
    }

    // Apply status filter
    switch (selectedFilter.value) {
      case 'pending':
        filtered = filtered.where((task) => !task.isCompleted).toList();
        break;
      case 'completed':
        filtered = filtered.where((task) => task.isCompleted).toList();
        break;
      case 'overdue':
        filtered = filtered.where((task) => task.isOverdue).toList();
        break;
      case 'today':
        final today = DateTime.now();
        filtered = filtered.where((task) {
          return task.dueDate.year == today.year &&
              task.dueDate.month == today.month &&
              task.dueDate.day == today.day;
        }).toList();
        break;
    }

    // Apply priority filter
    if (selectedPriority.value != 'all') {
      filtered = filtered.where((task) => task.priority == selectedPriority.value).toList();
    }

    // Apply category filter
    if (selectedCategory.value != 'all') {
      filtered = filtered.where((task) => task.category == selectedCategory.value).toList();
    }

    // Apply sorting
    switch (selectedSort.value) {
      case 'dueDate':
        filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        break;
      case 'priority':
        final priorityOrder = {'high': 0, 'medium': 1, 'low': 2};
        filtered.sort((a, b) {
          final aOrder = priorityOrder[a.priority] ?? 1;
          final bOrder = priorityOrder[b.priority] ?? 1;
          return aOrder.compareTo(bOrder);
        });
        break;
      case 'title':
        filtered.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'created':
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'progress':
        filtered.sort((a, b) => b.completionPercentage.compareTo(a.completionPercentage));
        break;
    }

    _filteredTasks.value = filtered;
  }

  // Filter methods
  void setFilter(String filter) => selectedFilter.value = filter;
  void setSort(String sort) => selectedSort.value = sort;
  void setPriorityFilter(String priority) => selectedPriority.value = priority;
  void setCategoryFilter(String category) => selectedCategory.value = category;
  void setSearchQuery(String query) => searchQuery.value = query.trim();

  void clearFilters() {
    selectedFilter.value = 'all';
    selectedPriority.value = 'all';
    selectedCategory.value = 'all';
    searchQuery.value = '';
  }

  // Utility methods
  Task? getTaskById(String id) {
    return _allTasks.firstWhereOrNull((task) => task.id == id);
  }

  List<Task> getTasksForDate(DateTime date) {
    return _allTasks.where((task) {
      return task.dueDate.year == date.year &&
          task.dueDate.month == date.month &&
          task.dueDate.day == date.day;
    }).toList();
  }

  Map<String, int> getTaskStatistics() {
    return {
      'total': totalTasks,
      'completed': completedTasksCount,
      'pending': pendingTasksCount,
      'overdue': overdueTasksCount,
    };
  }

  // UI Helper methods
  void _showSuccessSnackbar(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  void _showBadgeEarnedDialog(List<String> badgeIds) {
    // This will be implemented when we create the badge dialog
    Get.snackbar(
      'Achievement Unlocked! 🎉',
      'You earned ${badgeIds.length} new badge${badgeIds.length > 1 ? 's' : ''}!',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.purple,
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }

  void showTaskDetails(Task task) {
    // Navigate to task details page
    Get.toNamed('/task-details', arguments: task);
  }

  void showCreateTaskDialog() {
    Get.toNamed('/create-task');
  }

  void showEditTaskDialog(Task task) {
    Get.toNamed('/edit-task', arguments: task);
  }

  void showProgressView() {
    Get.toNamed('/progress');
  }

  // Update method to trigger UI rebuild for progress updates
  void refreshProgress() {
    update(); // This will trigger GetBuilder rebuild
  }

  // Reschedule daily notifications when tasks change
  void _rescheduleNotifications() {
    try {
      // Reschedule the daily reminder with updated task counts
      NotificationService().scheduleDailyTaskReminder();
    } catch (e) {
      debugPrint('Failed to reschedule notifications: $e');
    }
  }

  @override
  void onClose() {
    super.onClose();
  }
}