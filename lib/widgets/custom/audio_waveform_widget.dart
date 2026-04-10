import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Waveform visualization
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomPaint(
              painter: WaveformPainter(
                isRecording: isRecording,
                audioLevel: audioLevel.value,
              ),
              size: Size.infinite,
            ),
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
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF028090),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isRecording ? 'Recording...' : 'Paused',
                  style: TextStyle(
                    fontSize: 14,
                    color: isRecording ? Colors.red : Colors.grey,
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 16),

          // Audio level indicator
          Obx(() {
            return ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                minHeight: 4,
                value: audioLevel.value.clamp(0.0, 1.0),
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  audioLevel.value > 0.7
                      ? Colors.red
                      : audioLevel.value > 0.3
                          ? Colors.amber
                          : Colors.green,
                ),
              ),
            );
          }),
        ],
      ),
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
      ..color = const Color(0xFF028090)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final centerY = size.height / 2;
    final barWidth = 4.0;
    const barSpacing = 8.0;
    final barCount = (size.width / (barWidth + barSpacing)).toInt();

    // Draw animated bars
    for (int i = 0; i < barCount; i++) {
      final x = i * (barWidth + barSpacing) + barSpacing / 2;
      
      // Generate height based on audio level and animation
      final baseHeight = 10.0;
      final animatedHeight = isRecording 
          ? baseHeight + (audioLevel * 30) + (i % 3) * 5
          : baseHeight + (i % 2) * 3;

      // Draw bar
      canvas.drawLine(
        Offset(x, centerY - animatedHeight / 2),
        Offset(x, centerY + animatedHeight / 2),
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
