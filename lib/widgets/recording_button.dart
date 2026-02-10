import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum RecordingButtonState { idle, recording, disabled }

class RecordingButton extends StatefulWidget {
  final RecordingButtonState state;
  final VoidCallback? onTap;
  final double size;
  final Color? idleColor;
  final Color? recordingColor;
  final Color? disabledColor;

  const RecordingButton({
    super.key,
    this.state = RecordingButtonState.idle,
    this.onTap,
    this.size = 100.0,
    this.idleColor,
    this.recordingColor,
    this.disabledColor,
  });

  @override
  State<RecordingButton> createState() => _RecordingButtonState();
}

class _RecordingButtonState extends State<RecordingButton>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _scaleController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scaleAnimation;
  late AnimationController _ringController;

  @override
  void initState() {
    super.initState();

    // Pulse animation for recording state
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Scale animation for tap feedback
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );

    // Ring expansion animation
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _updateAnimations();
  }

  @override
  void didUpdateWidget(RecordingButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _updateAnimations();
    }
  }

  void _updateAnimations() {
    if (widget.state == RecordingButtonState.recording) {
      _pulseController.repeat(reverse: true);
      _ringController.repeat();
    } else {
      _pulseController.stop();
      _pulseController.reset();
      _ringController.stop();
      _ringController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scaleController.dispose();
    _ringController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.state != RecordingButtonState.disabled) {
      _scaleController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    _scaleController.reverse();
  }

  void _handleTapCancel() {
    _scaleController.reverse();
  }

  void _handleTap() {
    if (widget.state != RecordingButtonState.disabled && widget.onTap != null) {
      HapticFeedback.mediumImpact();
      widget.onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final Color idleColor = widget.idleColor ?? theme.colorScheme.primary;
    final Color recordingColor = widget.recordingColor ?? const Color(0xFFE53935);
    final Color disabledColor = widget.disabledColor ?? Colors.grey[400]!;

    Color buttonColor;
    IconData icon;
    double iconSize = widget.size * 0.4;

    switch (widget.state) {
      case RecordingButtonState.idle:
        buttonColor = idleColor;
        icon = Icons.mic;
        break;
      case RecordingButtonState.recording:
        buttonColor = recordingColor;
        icon = Icons.stop;
        iconSize = widget.size * 0.35;
        break;
      case RecordingButtonState.disabled:
        buttonColor = disabledColor;
        icon = Icons.mic_off;
        break;
    }

    return SizedBox(
      width: widget.size * 1.5,
      height: widget.size * 1.5,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse rings (only when recording)
          if (widget.state == RecordingButtonState.recording) ...[
            _buildPulseRing(0.0, buttonColor),
            _buildPulseRing(0.33, buttonColor),
            _buildPulseRing(0.66, buttonColor),
          ],

          // Main button
          GestureDetector(
            onTapDown: _handleTapDown,
            onTapUp: _handleTapUp,
            onTapCancel: _handleTapCancel,
            onTap: _handleTap,
            child: AnimatedBuilder(
              animation: Listenable.merge([_scaleAnimation, _pulseAnimation]),
              builder: (context, child) {
                final scale = widget.state == RecordingButtonState.recording
                    ? _scaleAnimation.value * (0.95 + (_pulseAnimation.value - 1.0) * 0.1)
                    : _scaleAnimation.value;

                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: widget.state != RecordingButtonState.disabled
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                buttonColor,
                                Color.lerp(buttonColor, Colors.black, 0.2)!,
                              ],
                            )
                          : null,
                      color: widget.state == RecordingButtonState.disabled
                          ? buttonColor
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: buttonColor.withValues(
                            alpha: widget.state == RecordingButtonState.recording
                                ? 0.5
                                : 0.3,
                          ),
                          blurRadius: widget.state == RecordingButtonState.recording
                              ? 20
                              : 12,
                          spreadRadius: widget.state == RecordingButtonState.recording
                              ? 2
                              : 0,
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: iconSize,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPulseRing(double delay, Color color) {
    return AnimatedBuilder(
      animation: _ringController,
      builder: (context, child) {
        final progress = (_ringController.value + delay) % 1.0;
        final opacity = (1.0 - progress).clamp(0.0, 0.4);
        final scale = 1.0 + (progress * 0.5);

        return Transform.scale(
          scale: scale,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withValues(alpha: opacity),
                width: 3,
              ),
            ),
          ),
        );
      },
    );
  }
}
