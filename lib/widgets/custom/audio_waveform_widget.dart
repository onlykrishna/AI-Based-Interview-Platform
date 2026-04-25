import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../glass_container.dart';
import 'dart:math' as math;

class AudioWaveformWidget extends StatelessWidget {
  final RxInt recordingDuration;
  final RxDouble audioLevel;
  final bool isRecording;
  final List<double> waveformData;

  const AudioWaveformWidget({
    Key? key,
    required this.recordingDuration,
    required this.audioLevel,
    required this.isRecording,
    this.waveformData = const [],
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Waveform visualization in a Glass Container
        GlassContainer(
          height: 180,
          padding: const EdgeInsets.symmetric(vertical: 32),
          color: AppColors.cardBg,
          opacity: 0.4,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Waveform bars
              Expanded(
                child: Obx(() => CustomPaint(
                  painter: WaveformPainter(
                    isRecording: isRecording,
                    audioLevel: audioLevel.value,
                  ),
                  size: Size.infinite,
                )),
              ),
              const SizedBox(height: 16),
              
              // Duration display
              Obx(() {
                final minutes = recordingDuration.value ~/ 60;
                final seconds = recordingDuration.value % 60;
                final formattedTime =
                    '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

                return Column(
                  children: [
                    Text(
                      formattedTime,
                      style: const TextStyle(
                        fontSize: 32,
                        fontFamily: 'Courier', // Monospaced for timer
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isRecording)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        Text(
                          isRecording ? 'LIVE STREAMING' : 'READY TO RECORD',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w800,
                            color: isRecording ? Colors.red : Colors.white.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

class WaveformPainter extends CustomPainter {
  final bool isRecording;
  final double audioLevel;

  WaveformPainter({
    required this.isRecording,
    required this.audioLevel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.neonCyan, AppColors.primaryBlue],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = AppColors.neonCyan.withOpacity(0.3)
      ..strokeWidth = 6
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
      ..strokeCap = StrokeCap.round;

    final centerY = size.height / 2;
    const barWidth = 4.0;
    const barSpacing = 6.0;
    final barCount = (size.width / (barWidth + barSpacing)).toInt();
    
    final random = math.Random(42); // Seed for consistent jitter

    for (int i = 0; i < barCount; i++) {
      final x = i * (barWidth + barSpacing) + barSpacing / 2;
      
      // Distance from center for tapered effect
      final distanceFromCenter = (i - barCount / 2).abs() / (barCount / 2);
      final taper = 1.0 - math.pow(distanceFromCenter, 2);
      
      // Height calculation
      double barHeight;
      if (isRecording) {
        // Dynamic height based on audio level + slight random jitter
        final jitter = random.nextDouble() * 10;
        barHeight = (15 + (audioLevel * 100) + jitter) * taper;
      } else {
        // Idle breathing effect
        barHeight = (5 + math.sin(i * 0.2) * 5) * taper;
      }

      // Clamp height
      barHeight = barHeight.clamp(4.0, size.height - 20);

      // Draw Glow
      canvas.drawLine(
        Offset(x, centerY - barHeight / 2),
        Offset(x, centerY + barHeight / 2),
        glowPaint,
      );

      // Draw Main Bar
      canvas.drawLine(
        Offset(x, centerY - barHeight / 2),
        Offset(x, centerY + barHeight / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(WaveformPainter oldDelegate) {
    return oldDelegate.audioLevel != audioLevel ||
        oldDelegate.isRecording != isRecording;
  }
}
