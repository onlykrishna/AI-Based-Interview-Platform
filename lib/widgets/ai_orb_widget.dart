import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_colors.dart';

class AiOrbWidget extends StatefulWidget {
  final bool isSpeaking;
  final bool isRecording;
  final double? size;

  const AiOrbWidget({
    Key? key,
    required this.isSpeaking,
    required this.isRecording,
    this.size,
  }) : super(key: key);

  @override
  State<AiOrbWidget> createState() => _AiOrbWidgetState();
}

class _AiOrbWidgetState extends State<AiOrbWidget> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(AiOrbWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSpeaking || widget.isRecording) {
      _pulseController.duration = const Duration(milliseconds: 1000);
    } else {
      _pulseController.duration = const Duration(milliseconds: 3000);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size ?? 200.0;
    final orbColor = widget.isRecording 
        ? Colors.redAccent 
        : (widget.isSpeaking ? AppColors.primary : AppColors.primary.withOpacity(0.5));

    return AnimatedBuilder(
      animation: Listenable.merge([_pulseController, _rotationController]),
      builder: (context, child) {
        return Center(
          child: SizedBox(
            width: size * 1.5,
            height: size * 1.5,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer Glow
                Container(
                  width: size * _pulseAnimation.value,
                  height: size * _pulseAnimation.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: orbColor.withOpacity(0.2),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
                
                // Rotating Rings
                Transform.rotate(
                  angle: _rotationController.value * 2 * math.pi,
                  child: Container(
                    width: size * 0.9,
                    height: size * 0.9,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: orbColor.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                  ),
                ),
                
                Transform.rotate(
                  angle: -_rotationController.value * 4 * math.pi,
                  child: Container(
                    width: size * 0.8,
                    height: size * 0.8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: orbColor.withOpacity(0.05),
                        width: 2,
                      ),
                    ),
                  ),
                ),

                // Core Orb
                Container(
                  width: size * 0.6 * (widget.isSpeaking ? _pulseAnimation.value : 1.0),
                  height: size * 0.6 * (widget.isSpeaking ? _pulseAnimation.value : 1.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        orbColor,
                        orbColor.withOpacity(0.8),
                        orbColor.withOpacity(0.2),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.4, 0.8, 1.0],
                    ),
                  ),
                ),
                
                // Central Intelligence Dot
                Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.white, blurRadius: 10, spreadRadius: 2),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
