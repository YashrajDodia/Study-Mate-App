import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../data/models/task.dart';
import '../../../data/services/database_service.dart';
import '../../tasks/controllers/task_controller.dart';

enum TimerState { idle, running, paused, break_, longBreak }
enum TimerType { focus, shortBreak, longBreak }

class PomodoroController extends GetxController {
  // Timer state
  final Rx<TimerState> _timerState = TimerState.idle.obs;
  final Rx<TimerType> _currentType = TimerType.focus.obs;
  
  // Time values (in seconds)
  final RxInt _currentTime = 0.obs;
  final RxInt _initialTime = 0.obs;
  
  // Session counts
  final RxInt _completedPomodoros = 0.obs;
  final RxInt _totalSessions = 0.obs;
  
  // Current task
  final Rx<Task?> _currentTask = Rx<Task?>(null);
  
  // Settings
  final RxInt focusDuration = 25.obs; // minutes
  final RxInt shortBreakDuration = 5.obs; // minutes
  final RxInt longBreakDuration = 15.obs; // minutes
  final RxInt longBreakInterval = 4.obs; // after how many pomodoros
  
  // Timer instance
  Timer? _timer;
  
  // Dependencies
  late TaskController _taskController;
  
  // Getters
  TimerState get timerState => _timerState.value;
  TimerType get currentType => _currentType.value;
  int get currentTime => _currentTime.value;
  int get initialTime => _initialTime.value;
  int get completedPomodoros => _completedPomodoros.value;
  int get totalSessions => _totalSessions.value;
  Task? get currentTask => _currentTask.value;
  
  // Progress getter (0.0 to 1.0)
  double get progress {
    if (_initialTime.value == 0) return 0.0;
    return 1.0 - (_currentTime.value / _initialTime.value);
  }
  
  // Formatted time display
  String get formattedTime {
    final minutes = _currentTime.value ~/ 60;
    final seconds = _currentTime.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
  
  // Is timer running
  bool get isRunning => _timerState.value == TimerState.running;
  bool get isPaused => _timerState.value == TimerState.paused;
  bool get isIdle => _timerState.value == TimerState.idle;
  bool get isBreak => _timerState.value == TimerState.break_ || _timerState.value == TimerState.longBreak;
  
  // Current session name
  String get currentSessionName {
    switch (_currentType.value) {
      case TimerType.focus:
        return 'Focus Time';
      case TimerType.shortBreak:
        return 'Short Break';
      case TimerType.longBreak:
        return 'Long Break';
    }
  }
  
  // Session color
  Color get currentSessionColor {
    switch (_currentType.value) {
      case TimerType.focus:
        return const Color(0xFFEF4444); // Red
      case TimerType.shortBreak:
        return const Color(0xFF10B981); // Green
      case TimerType.longBreak:
        return const Color(0xFF8B5CF6); // Purple
    }
  }

  @override
  void onInit() {
    super.onInit();
    _taskController = Get.find<TaskController>();
    _loadSettings().then((_) {
      _initializeTimer();
    });
  }

  Future<void> _loadSettings() async {
    try {
      focusDuration.value = await DatabaseService.getDefaultPomodoroDuration();
      shortBreakDuration.value = await DatabaseService.getDefaultBreakDuration();
      longBreakDuration.value = await DatabaseService.getDefaultLongBreakDuration();
    } catch (e) {
      // Use default values if database fails
      focusDuration.value = 25;
      shortBreakDuration.value = 5;
      longBreakDuration.value = 15;
    }
  }

  void _initializeTimer() {
    _setTimerForCurrentType();
  }

  void _setTimerForCurrentType() {
    int minutes;
    switch (_currentType.value) {
      case TimerType.focus:
        minutes = focusDuration.value;
        break;
      case TimerType.shortBreak:
        minutes = shortBreakDuration.value;
        break;
      case TimerType.longBreak:
        minutes = longBreakDuration.value;
        break;
    }
    
    _initialTime.value = minutes * 60;
    _currentTime.value = _initialTime.value;
  }

  // Timer control methods
  void startTimer() {
    if (_timerState.value == TimerState.idle) {
      _setTimerForCurrentType();
    }
    
    _timerState.value = TimerState.running;
    _startCountdown();
  }

  void pauseTimer() {
    _timerState.value = TimerState.paused;
    _timer?.cancel();
  }

  void resumeTimer() {
    if (_timerState.value == TimerState.paused) {
      _timerState.value = TimerState.running;
      _startCountdown();
    }
  }

  void stopTimer() {
    _timer?.cancel();
    _timerState.value = TimerState.idle;
    _setTimerForCurrentType();
  }

  void resetTimer() {
    _timer?.cancel();
    _timerState.value = TimerState.idle;
    _setTimerForCurrentType();
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_currentTime.value > 0) {
        _currentTime.value--;
      } else {
        _onTimerComplete();
      }
    });
  }

  void _onTimerComplete() {
    _timer?.cancel();
    
    if (_currentType.value == TimerType.focus) {
      _onFocusSessionComplete();
    } else {
      _onBreakComplete();
    }
    
    // Play completion sound/notification
    _playCompletionSound();
    _showCompletionNotification();
  }

  void _onFocusSessionComplete() {
    _completedPomodoros.value++;
    _totalSessions.value++;
    
    // Update task progress if there's a current task
    if (_currentTask.value != null) {
      _updateTaskProgress();
    }
    
    // Determine next session type
    if (_completedPomodoros.value % longBreakInterval.value == 0) {
      _startLongBreak();
    } else {
      _startShortBreak();
    }
  }
  
  Future<void> _updateTaskProgress() async {
    if (_currentTask.value == null) return;
    
    await _taskController.addPomodoroSession(_currentTask.value!.id);
    // Refresh the current task data to get updated pomodoro count
    final updatedTask = _taskController.getTaskById(_currentTask.value!.id);
    if (updatedTask != null) {
      _currentTask.value = updatedTask;
    }
  }

  void _onBreakComplete() {
    _totalSessions.value++;
    _startFocusSession();
  }

  void _startFocusSession() {
    _currentType.value = TimerType.focus;
    _timerState.value = TimerState.idle;
    _setTimerForCurrentType();
    
    // Auto-start if enabled
    // startTimer(); // Uncomment if you want auto-start
  }

  void _startShortBreak() {
    _currentType.value = TimerType.shortBreak;
    _timerState.value = TimerState.break_;
    _setTimerForCurrentType();
    startTimer();
  }

  void _startLongBreak() {
    _currentType.value = TimerType.longBreak;
    _timerState.value = TimerState.longBreak;
    _setTimerForCurrentType();
    startTimer();
  }

  // Task management
  void setCurrentTask(Task? task) {
    _currentTask.value = task;
    if (task != null) {
      // Update focus duration from task settings
      focusDuration.value = task.pomodoroDuration;
      if (_currentType.value == TimerType.focus && _timerState.value == TimerState.idle) {
        _setTimerForCurrentType();
      }
    }
  }

  void clearCurrentTask() {
    _currentTask.value = null;
  }

  // Settings management
  Future<void> updateFocusDuration(int minutes) async {
    focusDuration.value = minutes;
    await DatabaseService.setDefaultPomodoroDuration(minutes);
    if (_currentType.value == TimerType.focus && _timerState.value == TimerState.idle) {
      _setTimerForCurrentType();
    }
  }

  Future<void> updateShortBreakDuration(int minutes) async {
    shortBreakDuration.value = minutes;
    await DatabaseService.setDefaultBreakDuration(minutes);
    if (_currentType.value == TimerType.shortBreak && _timerState.value == TimerState.idle) {
      _setTimerForCurrentType();
    }
  }

  Future<void> updateLongBreakDuration(int minutes) async {
    longBreakDuration.value = minutes;
    await DatabaseService.setDefaultLongBreakDuration(minutes);
    if (_currentType.value == TimerType.longBreak && _timerState.value == TimerState.idle) {
      _setTimerForCurrentType();
    }
  }

  void updateLongBreakInterval(int sessions) {
    longBreakInterval.value = sessions;
  }

  // Session management
  void skipCurrentSession() {
    _timer?.cancel();
    
    if (_currentType.value == TimerType.focus) {
      // Skip to break - determine which type
      if ((_completedPomodoros.value + 1) % longBreakInterval.value == 0) {
        _startLongBreak();
      } else {
        _startShortBreak();
      }
    } else {
      // Skip break, go to focus
      _startFocusSession();
    }
  }

  void forceStartFocusSession() {
    _currentType.value = TimerType.focus;
    _timerState.value = TimerState.idle;
    _setTimerForCurrentType();
  }

  void forceStartBreak({bool longBreak = false}) {
    _currentType.value = longBreak ? TimerType.longBreak : TimerType.shortBreak;
    _timerState.value = longBreak ? TimerState.longBreak : TimerState.break_;
    _setTimerForCurrentType();
  }

  // Statistics
  int get totalFocusTime {
    return _completedPomodoros.value * focusDuration.value;
  }

  int get totalBreakTime {
    // Estimate based on completed sessions
    int shortBreaks = _completedPomodoros.value - (_completedPomodoros.value ~/ longBreakInterval.value);
    int longBreaks = _completedPomodoros.value ~/ longBreakInterval.value;
    
    return (shortBreaks * shortBreakDuration.value) + (longBreaks * longBreakDuration.value);
  }

  Map<String, int> getSessionStatistics() {
    return {
      'completed_pomodoros': _completedPomodoros.value,
      'total_sessions': _totalSessions.value,
      'focus_minutes': totalFocusTime,
      'break_minutes': totalBreakTime,
    };
  }

  // Reset all progress
  void resetProgress() {
    _completedPomodoros.value = 0;
    _totalSessions.value = 0;
    stopTimer();
    _startFocusSession();
  }

  // Quick actions
  void addQuickFocusSession(int minutes) {
    _timer?.cancel();
    _currentType.value = TimerType.focus;
    _timerState.value = TimerState.idle;
    _initialTime.value = minutes * 60;
    _currentTime.value = _initialTime.value;
  }

  void addQuickBreak(int minutes) {
    _timer?.cancel();
    _currentType.value = TimerType.shortBreak;
    _timerState.value = TimerState.break_;
    _initialTime.value = minutes * 60;
    _currentTime.value = _initialTime.value;
  }

  // Audio and notifications
  void _playCompletionSound() {
    // Implementation for playing completion sound
    // This would typically use an audio plugin
    Get.snackbar(
      'Timer Complete! 🎉',
      '${currentSessionName} finished',
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 3),
      backgroundColor: currentSessionColor,
      colorText: Colors.white,
    );
  }

  void _showCompletionNotification() {
    // Implementation for showing local notification
    // This would typically use a notification plugin
  }

  // Motivational messages
  String getMotivationalMessage() {
    if (_currentType.value == TimerType.focus) {
      final messages = [
        'Stay focused! You got this! 💪',
        'Great job staying concentrated! 🎯',
        'Focus mode activated! Time to shine! ✨',
        'You\'re doing amazing! Keep going! 🚀',
        'Deep work time! Make it count! 🧠',
      ];
      return messages[DateTime.now().millisecond % messages.length];
    } else {
      final messages = [
        'Well deserved break! Relax and recharge! 😌',
        'Take a deep breath and stretch! 🌸',
        'Break time! You\'ve earned it! ☕',
        'Recharge your energy! Come back stronger! 🔋',
        'Rest well! Great focus session! 🌟',
      ];
      return messages[DateTime.now().millisecond % messages.length];
    }
  }

  // Get next session info
  String getNextSessionInfo() {
    if (_currentType.value == TimerType.focus) {
      bool isLongBreak = (_completedPomodoros.value + 1) % longBreakInterval.value == 0;
      return isLongBreak ? 'Long break next!' : 'Short break next!';
    } else {
      return 'Focus session next!';
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}