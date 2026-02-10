import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class AudioWaveform extends StatefulWidget {
  final Stream<double>? amplitudeStream;
  final bool isActive;
  final Color? activeColor;
  final Color? inactiveColor;
  final int barCount;
  final double barWidth;
  final double barSpacing;
  final double maxHeight;
  final double minHeight;
  final BorderRadius? barBorderRadius;

  const AudioWaveform({
    super.key,
    this.amplitudeStream,
    this.isActive = false,
    this.activeColor,
    this.inactiveColor,
    this.barCount = 30,
    this.barWidth = 4.0,
    this.barSpacing = 2.0,
    this.maxHeight = 60.0,
    this.minHeight = 4.0,
    this.barBorderRadius,
  });

  @override
  State<AudioWaveform> createState() => _AudioWaveformState();
}

class _AudioWaveformState extends State<AudioWaveform>
    with SingleTickerProviderStateMixin {
  late List<double> _barHeights;
  late AnimationController _animationController;
  StreamSubscription<double>? _amplitudeSubscription;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _barHeights = List.filled(widget.barCount, 0.0);

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    )..addListener(() {
        setState(() {});
      });

    _subscribeToAmplitude();
  }

  @override
  void didUpdateWidget(AudioWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.amplitudeStream != widget.amplitudeStream) {
      _amplitudeSubscription?.cancel();
      _subscribeToAmplitude();
    }

    if (!widget.isActive && oldWidget.isActive) {
      // Fade out bars when inactive
      _fadeOutBars();
    }
  }

  void _subscribeToAmplitude() {
    _amplitudeSubscription?.cancel();

    if (widget.amplitudeStream != null) {
      _amplitudeSubscription = widget.amplitudeStream!.listen((amplitude) {
        if (widget.isActive) {
          _updateBarsWithAmplitude(amplitude);
        }
      });
    }
  }

  void _updateBarsWithAmplitude(double amplitude) {
    // Shift bars left and add new value
    for (int i = 0; i < _barHeights.length - 1; i++) {
      _barHeights[i] = _barHeights[i + 1];
    }

    // Add variation to make it look more natural
    final variation = (_random.nextDouble() * 0.3) - 0.15;
    final newHeight = (amplitude + variation).clamp(0.0, 1.0);
    _barHeights[_barHeights.length - 1] = newHeight;

    _animationController.forward(from: 0);
  }

  void _fadeOutBars() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 50));

      if (!mounted) return false;

      bool anyNonZero = false;
      for (int i = 0; i < _barHeights.length; i++) {
        if (_barHeights[i] > 0) {
          _barHeights[i] = (_barHeights[i] - 0.1).clamp(0.0, 1.0);
          anyNonZero = true;
        }
      }

      setState(() {});
      return anyNonZero && !widget.isActive;
    });
  }

  @override
  void dispose() {
    _amplitudeSubscription?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor =
        widget.activeColor ?? Theme.of(context).colorScheme.primary;
    final inactiveColor = widget.inactiveColor ?? Colors.grey[300]!;
    final barRadius = widget.barBorderRadius ?? BorderRadius.circular(2);

    return SizedBox(
      height: widget.maxHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(widget.barCount, (index) {
          final normalizedHeight = _barHeights[index];
          final height = widget.minHeight +
              (normalizedHeight * (widget.maxHeight - widget.minHeight));

          // Create gradient effect for active bars
          final color = widget.isActive && normalizedHeight > 0
              ? Color.lerp(
                  activeColor.withValues(alpha: 0.6),
                  activeColor,
                  normalizedHeight,
                )!
              : inactiveColor;

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: widget.barSpacing / 2),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 80),
              curve: Curves.easeOut,
              width: widget.barWidth,
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: barRadius,
                boxShadow: widget.isActive && normalizedHeight > 0.5
                    ? [
                        BoxShadow(
                          color: activeColor.withValues(alpha: 0.3),
                          blurRadius: 4,
                          spreadRadius: 0,
                        ),
                      ]
                    : null,
              ),
            ),
          );
        }),
      ),
    );
  }
}
