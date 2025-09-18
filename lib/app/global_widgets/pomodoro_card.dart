import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/theme/app_colors.dart';
import '../modules/pomodoro/controllers/pomodoro_controller.dart';

class PomodoroCard extends StatelessWidget {
  final PomodoroController controller;

  const PomodoroCard({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Obx(() {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                controller.currentSessionColor,
                controller.currentSessionColor.withOpacity(0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: controller.currentSessionColor.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              // Session type and task info
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.currentSessionName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (controller.currentTask != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          controller.currentTask!.title,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${controller.completedPomodoros}/${controller.longBreakInterval}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              
              // Timer display
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 4,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Progress circle
                    SizedBox(
                      width: 192,
                      height: 192,
                      child: CircularProgressIndicator(
                        value: controller.progress,
                        strokeWidth: 8,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                    
                    // Time display
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          controller.formattedTime,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          controller.isBreak 
                              ? 'Take a break!' 
                              : 'Stay focused!',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Control buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Skip button
                  IconButton(
                    onPressed: controller.skipCurrentSession,
                    icon: const Icon(
                      Icons.skip_next,
                      color: Colors.white70,
                      size: 28,
                    ),
                  ),
                  
                  const SizedBox(width: 20),
                  
                  // Play/Pause button
                  GestureDetector(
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
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        controller.isRunning 
                            ? Icons.pause 
                            : Icons.play_arrow,
                        color: controller.currentSessionColor,
                        size: 32,
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 20),
                  
                  // Stop button
                  IconButton(
                    onPressed: controller.stopTimer,
                    icon: const Icon(
                      Icons.stop,
                      color: Colors.white70,
                      size: 28,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Next session info
              Text(
                controller.getNextSessionInfo(),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
