import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/data/services/database_service.dart';
import 'app/data/services/sample_data_service.dart';
import 'app/core/services/notification_service.dart';
import 'app/core/theme/app_theme.dart';
import 'app/modules/tasks/controllers/task_controller.dart';
import 'app/modules/pomodoro/controllers/pomodoro_controller.dart';
import 'app/modules/home/views/home_view.dart';
import 'app/modules/tasks/views/add_task_view.dart';
import 'app/modules/tasks/views/edit_task_view.dart';
import 'app/modules/tasks/views/tasks_list_view.dart';
import 'app/modules/tasks/views/task_details_view.dart';
import 'app/modules/pomodoro/views/pomodoro_view.dart';
import 'app/modules/progress/views/progress_view.dart';
import 'app/modules/about/views/about_us_view.dart';
import 'app/modules/splash/views/splash_view.dart';
import 'app/modules/splash/bindings/splash_binding.dart';
import 'app/routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive database
  await DatabaseService.init();
  
  // Populate with sample data for testing
  await SampleDataService.populateWithSampleData();
  
  // Initialize controllers
  Get.put(TaskController());
  Get.put(PomodoroController());
  
  // Initialize notification service
  try {
    await NotificationService().initialize();
    debugPrint('Notification service initialized successfully');
  } catch (e) {
    debugPrint('Failed to initialize notification service: $e');
  }
  
  runApp(StudyMateApp());
}

class StudyMateApp extends StatelessWidget {
  const StudyMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'StudyMate - Study Tracker',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      getPages: [
        GetPage(
          name: AppRoutes.splash,
          page: () => const SplashView(),
          binding: SplashBinding(),
        ),
        GetPage(
          name: AppRoutes.home,
          page: () => const HomeView(),
        ),
        GetPage(
          name: AppRoutes.tasks,
          page: () => const TasksListView(),
        ),
        // GetPage(
        //   name: AppRoutes.createTask,
        //   page: () => const AddTaskView(),
        // ),
        GetPage(
          name: '/add-task',
          page: () => const AddTaskView(),
        ),
        GetPage(
          name: AppRoutes.pomodoro,
          page: () => const PomodoroView(),
        ),
        GetPage(
          name: AppRoutes.taskDetails,
          page: () => const TaskDetailsView(),
        ),
        GetPage(
          name: AppRoutes.editTask,
          page: () => const EditTaskView(),
        ),
        GetPage(
          name: AppRoutes.progress,
          page: () => const ProgressView(),
        ),
        GetPage(
          name: AppRoutes.aboutUs,
          page: () => const AboutUsView(),
        ),
      ],
      // Fallback route
      unknownRoute: GetPage(
        name: '/notfound',
        page: () => const Scaffold(
          body: Center(
            child: Text('Page not found'),
          ),
        ),
      ),
    );
  }
}
