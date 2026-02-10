import 'package:flutter/material.dart';

class AIBadge extends StatelessWidget {
  final double size;
  final Color? backgroundColor;
  final Color? textColor;

  const AIBadge({
    super.key,
    this.size = 16,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? const Color(0xFFE8651A);
    final fgColor = textColor ?? Colors.white;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size * 0.4,
        vertical: size * 0.15,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Text(
        'AI',
        style: TextStyle(
          color: fgColor,
          fontSize: size * 0.6,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class CheckBadge extends StatelessWidget {
  final String text;
  final double size;

  const CheckBadge({
    super.key,
    this.text = 'Check',
    this.size = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size * 0.5,
        vertical: size * 0.2,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFD4930D).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(size * 0.25),
        border: Border.all(
          color: const Color(0xFFD4930D).withValues(alpha: 0.5),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: const Color(0xFFD4930D),
          fontSize: size * 0.6,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
