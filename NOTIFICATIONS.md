# Daily Task Notifications 📱

This feature provides daily morning notifications to keep users updated about their pending and due tasks.

## ✨ Features

- **Daily Reminders**: Automatic notifications sent every morning at 8:30 AM
- **Smart Messages**: Dynamic content based on actual task status
- **Cross-Platform**: Works on both Android and iOS
- **Interactive**: Tapping notifications navigates to tasks screen
- **Test Mode**: Button to test notifications during development

## 🔧 Implementation

### Key Components

1. **NotificationService**: Handles all notification operations
2. **TaskController Integration**: Automatically reschedules notifications when tasks change
3. **Permission Handling**: Requests appropriate permissions for each platform

### Message Types

The notification messages adapt to the user's current task status:

- **No tasks**: "Great! You have no pending tasks for today. Have a wonderful day! ✨"
- **Tasks due today**: "You have X tasks due today. Let's make today productive! 💪"
- **Overdue tasks**: "You have X overdue tasks. Let's make today productive! 💪"
- **Both**: "You have X tasks due today and Y overdue tasks. Let's make today productive! 💪"

### Scheduling

- **Time**: Every morning at 8:30 AM (configurable in NotificationService)
- **Timezone**: Automatically detects system timezone (defaults to Asia/Kolkata)
- **Frequency**: Daily recurring notifications
- **Updates**: Automatically reschedules when tasks are added, modified, or deleted

## 🎯 User Experience

1. **First Launch**: App requests notification permissions
2. **Background**: Service schedules daily notifications automatically
3. **Morning Reminder**: User receives personalized task summary at 8:30 AM
4. **Interaction**: Tapping notification opens the tasks screen
5. **Dynamic Updates**: Message content stays current as tasks change

## 🛠️ Testing

### Test Button (Development)
- Added to Tasks screen app bar (notification bell icon)
- Sends immediate test notification with current task status
- Shows success/error feedback via snackbar

### Manual Testing
1. Go to Tasks screen
2. Tap the notification bell icon
3. Check notification panel for test message
4. Tap notification to verify navigation works

## ⚙️ Configuration

### Timezone
Edit `NotificationService._getTimeZoneName()` to change the timezone:
```dart
return 'Asia/Kolkata'; // Change to your preferred timezone
```

### Notification Time
Edit `NotificationService.scheduleDailyTaskReminder()` to change the time:
```dart
var scheduledDate = tz.TZDateTime(
  tz.local,
  now.year,
  now.month,
  now.day,
  8,  // Hour (24-hour format)
  30, // Minute
);
```

## 📋 Dependencies Added

- `flutter_local_notifications: ^17.2.2` - Core notification functionality
- `timezone: ^0.9.4` - Timezone handling for scheduling
- `permission_handler: ^11.3.1` - Permission management

## 🔒 Permissions

### Android
- `POST_NOTIFICATIONS` (Android 13+)
- Automatically handled by the service

### iOS
- Alert, Badge, and Sound permissions
- Requested through the notification plugin

## 🚀 Future Enhancements

1. **Custom Times**: Allow users to set preferred notification time
2. **Task Categories**: Different notifications for different task categories
3. **Streak Tracking**: Notifications about task completion streaks
4. **Weekend Mode**: Different scheduling for weekends
5. **Do Not Disturb**: Respect system quiet hours

## 🧹 Production Notes

- Remove the test notification button from `tasks_list_view.dart`
- Consider adding a settings screen for notification preferences
- Monitor battery optimization settings that might affect scheduling
- Test thoroughly on different devices and OS versions