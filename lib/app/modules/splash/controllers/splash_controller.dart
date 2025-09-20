import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

class SplashController extends GetxController {
  Timer? _timer;
  final RxString status = 'Loading...'.obs;
  
  @override
  void onInit() {
    super.onInit();
    debugPrint('SplashController: onInit called');
    status.value = 'Initializing...';
    _navigateToHome();
  }
  
  @override
  void onReady() {
    super.onReady();
    debugPrint('SplashController: onReady called');
  }
  
  void _navigateToHome() {
    debugPrint('SplashController: Starting navigation timer');
    status.value = 'Loading your study space...';
    
    _timer = Timer(const Duration(seconds: 4), () {
      status.value = 'Navigating to home...';
      debugPrint('SplashController: Timer fired, navigating to home');
      
      try {
        Get.offAllNamed(AppRoutes.home);
        debugPrint('SplashController: Navigation to home successful');
        status.value = 'Navigation successful!';
      } catch (e) {
        debugPrint('SplashController: Navigation error: $e');
        status.value = 'Navigation failed, retrying...';
        // Fallback - try direct navigation
        Get.offNamed(AppRoutes.home);
      }
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    debugPrint('SplashController: Controller disposed');
    super.onClose();
  }
}