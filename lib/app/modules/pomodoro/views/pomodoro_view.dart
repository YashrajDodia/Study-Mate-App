import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../controllers/pomodoro_controller.dart';

class PomodoroView extends StatelessWidget {
  const PomodoroView({super.key});

  @override
  Widget build(BuildContext context) {
    final pomodoroController = Get.find<PomodoroController>();
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallHeight = screenHeight < 600;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.darkBackgroundGradient,
        ),
        child: SafeArea(
          child: isLandscape
              ? _buildLandscapeLayout(pomodoroController, context)
              : _buildPortraitLayout(pomodoroController, context, isSmallHeight),
        ),
      ),
    );
  }

  Widget _buildPortraitLayout(PomodoroController controller, BuildContext context, bool isSmallHeight) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Header
          _buildHeader(),
          SizedBox(height: isSmallHeight ? 12 : 20),

          // Main Timer Section
          Expanded(
            child: SingleChildScrollView(
              child: Obx(() => _buildTimerSection(controller, context)),
            ),
          ),

          // Control Panel
          _buildControlPanel(controller, context),
          
          SizedBox(height: isSmallHeight ? 8 : 16),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout(PomodoroController controller, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        children: [
          // Header
          _buildHeader(),
          const SizedBox(height: 8),
          
          // Main Content Row (Timer + Controls)
          Expanded(
            child: SingleChildScrollView(
              child: Row(
                children: [
                  // Timer Section (Left Side)
                  Expanded(
                    flex: 3,
                    child: Obx(() => _buildCompactTimerSection(controller, context)),
                  ),
                  const SizedBox(width: 16),
                  
                  // Control Panel (Right Side)
                  Expanded(
                    flex: 2,
                    child: _buildCompactControlPanel(controller, context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.textLight,
            size: 24,
          ),
        ),
        const Expanded(
          child: Text(
            'Focus Session',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textLight,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        IconButton(
          onPressed: () => _showSettings(),
          icon: const Icon(
            Icons.settings,
            color: AppColors.textLight,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildTimerSection(PomodoroController controller, BuildContext context) {
    final isSmallHeight = MediaQuery.of(context).size.height < 600;
    
    return Column(
      children: [
        // Current Task Info
        if (controller.currentTask != null) ...[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.task_alt,
                  color: Colors.white70,
                  size: 24,
                ),
                const SizedBox(height: 8),
                Text(
                  controller.currentTask!.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Pomodoro ${controller.currentTask!.pomodorosCompleted + 1}/${controller.currentTask!.pomodoroGoal}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isSmallHeight ? 16 : 30),
        ],

        // Session Type
        Obx(() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: controller.currentSessionColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: controller.currentSessionColor.withValues(alpha: 0.5),
              width: 2,
            ),
          ),
          child: Text(
            controller.currentSessionName.toUpperCase(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: controller.currentSessionColor,
              letterSpacing: 1.2,
            ),
          ),
        )),

        SizedBox(height: isSmallHeight ? 16 : 30),

        // Timer Circle
        LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = MediaQuery.of(context).size.height;
            final maxSize = constraints.maxWidth > 320 ? 280.0 : constraints.maxWidth - 40;
            final responsiveSize = isSmallHeight ? maxSize * 0.8 : maxSize;
            final circleSize = responsiveSize.clamp(160.0, 280.0);
            
            return Container(
              width: circleSize,
              height: circleSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3),
                  width: 6,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Progress Circle
                  Obx(() => SizedBox(
                    width: circleSize - 12,
                    height: circleSize - 12,
                    child: CircularProgressIndicator(
                      value: controller.progress,
                      strokeWidth: 12,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        controller.currentSessionColor,
                      ),
                    ),
                  )),

                    // Time Display
                    Obx(() => Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          child: Text(
                            controller.formattedTime,
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              controller.getMotivationalMessage(),
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    )),
                ],
              ),
            );
          },
        ),

        SizedBox(height: isSmallHeight ? 16 : 30),

        // Next Session Info
        Obx(() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            controller.getNextSessionInfo(),
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
        )),
      ],
    );
  }

  Widget _buildControlPanel(PomodoroController controller, BuildContext context) {
    final isSmallHeight = MediaQuery.of(context).size.height < 600;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isSmallHeight ? 16 : 24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Main Control Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Skip Button
              Obx(() => _buildControlButton(
                icon: Icons.skip_next,
                isEnabled: !controller.isIdle,
                onPressed: controller.isIdle ? null : controller.skipCurrentSession,
              )),

              // Main Play/Pause Button
              Obx(() => GestureDetector(
                    onTap: () {
                      if (controller.isRunning) {
                        controller.pauseTimer();
                      } else if (controller.isPaused) {
                        controller.resumeTimer();
                      } else {
                        controller.startTimer();
                      }
                    },
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: controller.currentSessionColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: controller.currentSessionColor.withValues(alpha: 0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(
                        controller.isRunning
                            ? Icons.pause
                            : Icons.play_arrow,
                        color: Colors.white,
                        size: 35,
                      ),
                    ),
                  )),

              // Stop Button
              Obx(() => _buildControlButton(
                icon: Icons.stop,
                isEnabled: !controller.isIdle,
                onPressed: controller.isIdle ? null : controller.stopTimer,
              )),
            ],
          ),

          const SizedBox(height: 20),

          // Session Stats
          Obx(() => IntrinsicHeight(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Completed',
                    '${controller.completedPomodoros}',
                    Icons.check_circle_outline,
                  ),
                ),
                Container(
                  width: 1,
                  color: Colors.white.withValues(alpha: 0.3),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Sessions',
                    '${controller.totalSessions}',
                    Icons.timeline,
                  ),
                ),
                Container(
                  width: 1,
                  color: Colors.white.withValues(alpha: 0.3),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Focus Time',
                    '${controller.totalFocusTime}min',
                    Icons.timer_outlined,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required bool isEnabled,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        icon,
        color: isEnabled ? Colors.white70 : Colors.white30,
        size: 28,
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: Colors.white70,
          size: 20,
        ),
        const SizedBox(height: 4),
        FittedBox(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ),
      ],
    );
  }

  void _showSettings() {
    final pomodoroController = Get.find<PomodoroController>();
    
    // Local variables to store temporary values
    final RxInt tempFocusDuration = pomodoroController.focusDuration.value.obs;
    final RxInt tempShortBreakDuration = pomodoroController.shortBreakDuration.value.obs;
    final RxInt tempLongBreakDuration = pomodoroController.longBreakDuration.value.obs;
    final RxInt tempLongBreakInterval = pomodoroController.longBreakInterval.value.obs;
    
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.cardLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: 400,
            maxHeight: 600,
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.settings,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Pomodoro Settings',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Settings Content
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Focus Duration Setting
                      _buildSettingCard(
                        title: 'Focus Duration',
                        description: 'Duration of focus sessions',
                        icon: Icons.timer,
                        color: const Color(0xFFEF4444),
                        currentValue: tempFocusDuration,
                        unit: 'minutes',
                        minValue: 5,
                        maxValue: 90,
                        step: 5,
                      ),
                      const SizedBox(height: 16),
                      
                      // Short Break Duration Setting
                      _buildSettingCard(
                        title: 'Short Break',
                        description: 'Duration of short breaks',
                        icon: Icons.coffee,
                        color: const Color(0xFF10B981),
                        currentValue: tempShortBreakDuration,
                        unit: 'minutes',
                        minValue: 1,
                        maxValue: 30,
                        step: 1,
                      ),
                      const SizedBox(height: 16),
                      
                      // Long Break Duration Setting
                      _buildSettingCard(
                        title: 'Long Break',
                        description: 'Duration of long breaks',
                        icon: Icons.free_breakfast,
                        color: const Color(0xFF8B5CF6),
                        currentValue: tempLongBreakDuration,
                        unit: 'minutes',
                        minValue: 5,
                        maxValue: 60,
                        step: 5,
                      ),
                      const SizedBox(height: 16),
                      
                      // Long Break Interval Setting
                      _buildSettingCard(
                        title: 'Long Break Interval',
                        description: 'Long break after N focus sessions',
                        icon: Icons.repeat,
                        color: const Color(0xFFF59E0B),
                        currentValue: tempLongBreakInterval,
                        unit: 'sessions',
                        minValue: 2,
                        maxValue: 10,
                        step: 1,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Action Buttons
              Column(
                children: [
                  // Reset to Defaults Button (Full Width)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        tempFocusDuration.value = 25;
                        tempShortBreakDuration.value = 5;
                        tempLongBreakDuration.value = 15;
                        tempLongBreakInterval.value = 4;
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: AppColors.accent.withValues(alpha: 0.8), width: 1.5),
                        backgroundColor: AppColors.accent.withValues(alpha: 0.05),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.refresh_rounded,
                            color: AppColors.accent,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Reset to Defaults',
                            style: TextStyle(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Save Button (Full Width)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        // Save all settings
                        await pomodoroController.updateFocusDuration(tempFocusDuration.value);
                        await pomodoroController.updateShortBreakDuration(tempShortBreakDuration.value);
                        await pomodoroController.updateLongBreakDuration(tempLongBreakDuration.value);
                        pomodoroController.updateLongBreakInterval(tempLongBreakInterval.value);
                        
                        Get.back();
                        
                        // Show success message
                        Get.snackbar(
                          'Settings Updated! ✅',
                          'Your Pomodoro preferences have been saved',
                          backgroundColor: AppColors.success,
                          colorText: Colors.white,
                          duration: const Duration(seconds: 2),
                          snackPosition: SnackPosition.TOP,
                          icon: const Icon(Icons.check_circle, color: Colors.white),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                        shadowColor: AppColors.primary.withValues(alpha: 0.3),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.save_rounded,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Save Settings',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  Widget _buildSettingCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required RxInt currentValue,
    required String unit,
    required int minValue,
    required int maxValue,
    required int step,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.surface,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Controls
          Obx(() => Row(
            children: [
              // Decrease Button
              InkWell(
                onTap: currentValue.value > minValue
                    ? () => currentValue.value = (currentValue.value - step).clamp(minValue, maxValue)
                    : null,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: currentValue.value > minValue
                        ? color.withValues(alpha: 0.1)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.remove,
                    color: currentValue.value > minValue
                        ? color
                        : AppColors.textSecondary.withValues(alpha: 0.5),
                    size: 16,
                  ),
                ),
              ),
              
              // Value Display
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${currentValue.value} $unit',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              
              // Increase Button
              InkWell(
                onTap: currentValue.value < maxValue
                    ? () => currentValue.value = (currentValue.value + step).clamp(minValue, maxValue)
                    : null,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: currentValue.value < maxValue
                        ? color.withValues(alpha: 0.1)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.add,
                    color: currentValue.value < maxValue
                        ? color
                        : AppColors.textSecondary.withValues(alpha: 0.5),
                    size: 16,
                  ),
                ),
              ),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildCompactTimerSection(PomodoroController controller, BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Current Task Info (Compact)
        if (controller.currentTask != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Text(
                  controller.currentTask!.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${controller.currentTask!.pomodorosCompleted + 1}/${controller.currentTask!.pomodoroGoal}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Session Type
        Obx(() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: controller.currentSessionColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: controller.currentSessionColor.withValues(alpha: 0.5),
              width: 2,
            ),
          ),
          child: Text(
            controller.currentSessionName.toUpperCase(),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: controller.currentSessionColor,
              letterSpacing: 1.0,
            ),
          ),
        )),

        const SizedBox(height: 16),

        // Compact Timer Circle
        LayoutBuilder(
          builder: (context, constraints) {
            final circleSize = (constraints.maxWidth * 0.8).clamp(120.0, 200.0);
            
            return Container(
              width: circleSize,
              height: circleSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3),
                  width: 4,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Progress Circle
                  Obx(() => SizedBox(
                    width: circleSize - 8,
                    height: circleSize - 8,
                    child: CircularProgressIndicator(
                      value: controller.progress,
                      strokeWidth: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        controller.currentSessionColor,
                      ),
                    ),
                  )),

                  // Time Display
                  Obx(() => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        child: Text(
                          controller.formattedTime,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            controller.getMotivationalMessage(),
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  )),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 16),

        // Next Session Info
        Obx(() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            controller.getNextSessionInfo(),
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
        )),
      ],
    );
  }

  Widget _buildCompactControlPanel(PomodoroController controller, BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Main Control Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Skip Button
              Obx(() => _buildCompactControlButton(
                icon: Icons.skip_next,
                isEnabled: !controller.isIdle,
                onPressed: controller.isIdle ? null : controller.skipCurrentSession,
              )),

              // Main Play/Pause Button
              Obx(() => GestureDetector(
                    onTap: () {
                      if (controller.isRunning) {
                        controller.pauseTimer();
                      } else if (controller.isPaused) {
                        controller.resumeTimer();
                      } else {
                        controller.startTimer();
                      }
                    },
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: controller.currentSessionColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: controller.currentSessionColor.withValues(alpha: 0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        controller.isRunning
                            ? Icons.pause
                            : Icons.play_arrow,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  )),

              // Stop Button
              Obx(() => _buildCompactControlButton(
                icon: Icons.stop,
                isEnabled: !controller.isIdle,
                onPressed: controller.isIdle ? null : controller.stopTimer,
              )),
            ],
          ),

          const SizedBox(height: 16),

          // Session Stats (Vertical Layout)
          Obx(() => Column(
            children: [
              _buildCompactStatItem(
                'Completed',
                '${controller.completedPomodoros}',
                Icons.check_circle_outline,
              ),
              const SizedBox(height: 8),
              _buildCompactStatItem(
                'Sessions',
                '${controller.totalSessions}',
                Icons.timeline,
              ),
              const SizedBox(height: 8),
              _buildCompactStatItem(
                'Focus Time',
                '${controller.totalFocusTime}min',
                Icons.timer_outlined,
              ),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildCompactControlButton({
    required IconData icon,
    required bool isEnabled,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        icon,
        color: isEnabled ? Colors.white70 : Colors.white30,
        size: 24,
      ),
    );
  }

  Widget _buildCompactStatItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          color: Colors.white70,
          size: 16,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
