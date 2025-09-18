import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import 'package:get/get.dart';
import '../../modules/tasks/controllers/task_controller.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const String _dailyTaskReminderChannelId = 'daily_task_reminder';
  static const int _dailyReminderNotificationId = 1000;

  /// Initialize the notification service
  Future<void> initialize() async {
    // Initialize timezone database
    tz.initializeTimeZones();
    
    // Set local timezone
    final locationName = await _getTimeZoneName();
    tz.setLocalLocation(tz.getLocation(locationName));

    // Android initialization settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    // Combined initialization settings
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    // Initialize the plugin
    await _notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Create notification channels
    await _createNotificationChannels();
    
    // Request permissions
    await requestPermissions();
    
    // Schedule daily reminders
    await scheduleDailyTaskReminder();
  }

  /// Get the system timezone name
  Future<String> _getTimeZoneName() async {
    try {
      // For development, use a default timezone
      // In production, you might want to detect this automatically
      return 'Asia/Kolkata'; // Change this to your preferred timezone
    } catch (e) {
      debugPrint('Error getting timezone: $e');
      return 'UTC';
    }
  }

  /// Create notification channels for Android
  Future<void> _createNotificationChannels() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      _dailyTaskReminderChannelId,
      'Daily Task Reminders',
      description: 'Daily reminders for pending and due tasks',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  /// Request notification permissions
  Future<bool> requestPermissions() async {
    bool permissionGranted = false;

    if (GetPlatform.isAndroid) {
      // For Android 13+ (API level 33+), we need to request POST_NOTIFICATIONS permission
      final status = await Permission.notification.request();
      permissionGranted = status.isGranted;
      
      if (!permissionGranted) {
        debugPrint('Notification permission denied on Android');
      }
    } else if (GetPlatform.isIOS) {
      // For iOS, request permissions through the notification plugin
      permissionGranted = await _notifications
              .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin>()
              ?.requestPermissions(
                alert: true,
                badge: true,
                sound: true,
              ) ??
          false;
      
      if (!permissionGranted) {
        debugPrint('Notification permission denied on iOS');
      }
    }

    return permissionGranted;
  }

  /// Schedule daily task reminder at 8:30 AM
  Future<void> scheduleDailyTaskReminder() async {
    try {
      // Cancel any existing daily reminder
      await _notifications.cancel(_dailyReminderNotificationId);

      // Schedule for 8:30 AM daily
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        8, // Hour: 8 AM
        30, // Minute: 30
      );

      // If the scheduled time has already passed today, schedule for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _notifications.zonedSchedule(
        _dailyReminderNotificationId,
        'Good Morning! 🌅',
        await _buildDailyReminderMessage(),
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _dailyTaskReminderChannelId,
            'Daily Task Reminders',
            channelDescription: 'Daily reminders for pending and due tasks',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
            enableVibration: true,
            styleInformation: BigTextStyleInformation(''),
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            sound: 'default',
          ),
        ),
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      debugPrint('Daily task reminder scheduled for: ${scheduledDate.toString()}');
    } catch (e) {
      debugPrint('Error scheduling daily reminder: $e');
    }
  }

  /// Build the daily reminder message based on tasks
  Future<String> _buildDailyReminderMessage() async {
    try {
      final taskController = Get.find<TaskController>();
      
      // Get today's tasks
      final todaysTasks = taskController.todaysTasks;
      final pendingTasks = todaysTasks.where((task) => !task.isCompleted).toList();
      final overdueTasks = taskController.overdueTasks.where((task) => !task.isCompleted).toList();
      
      String message = '';
      
      if (pendingTasks.isEmpty && overdueTasks.isEmpty) {
        message = 'Great! You have no pending tasks for today. Have a wonderful day! ✨';
      } else {
        final List<String> messageParts = [];
        
        if (pendingTasks.isNotEmpty) {
          messageParts.add('${pendingTasks.length} task${pendingTasks.length > 1 ? 's' : ''} due today');
        }
        
        if (overdueTasks.isNotEmpty) {
          messageParts.add('${overdueTasks.length} overdue task${overdueTasks.length > 1 ? 's' : ''}');
        }
        
        message = 'You have ${messageParts.join(' and ')}. Let\'s make today productive! 💪';
      }
      
      return message;
    } catch (e) {
      debugPrint('Error building reminder message: $e');
      return 'Don\'t forget to check your tasks today! 📝';
    }
  }

  /// Show an immediate notification for testing
  Future<void> showTestNotification() async {
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: AndroidNotificationDetails(
        _dailyTaskReminderChannelId,
        'Daily Task Reminders',
        channelDescription: 'Daily reminders for pending and due tasks',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: false,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _notifications.show(
      999,
      'Test Notification 🧪',
      await _buildDailyReminderMessage(),
      platformChannelSpecifics,
    );
  }

  /// Handle notification tap
  static void _onNotificationTap(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    
    // Navigate to tasks page when notification is tapped
    if (Get.currentRoute != '/tasks') {
      Get.toNamed('/tasks');
    }
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Cancel daily reminder
  Future<void> cancelDailyReminder() async {
    await _notifications.cancel(_dailyReminderNotificationId);
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    if (GetPlatform.isAndroid) {
      return await Permission.notification.isGranted;
    } else if (GetPlatform.isIOS) {
      final settings = await _notifications
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.getNotificationAppLaunchDetails();
      return settings?.didNotificationLaunchApp ?? false;
    }
    return false;
  }

  /// Get scheduled notifications (for debugging)
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
}