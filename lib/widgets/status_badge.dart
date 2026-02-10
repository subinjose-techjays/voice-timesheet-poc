import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

enum BadgeType {
  inProgress,
  completed,
  paid,
  unpaid,
  category,
  custom,
}

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeType type;
  final Color? customColor;
  final Color? customTextColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    this.type = BadgeType.custom,
    this.customColor,
    this.customTextColor,
    this.icon,
  });

  factory StatusBadge.inProgress() {
    return const StatusBadge(
      label: 'IN PROGRESS',
      type: BadgeType.inProgress,
    );
  }

  factory StatusBadge.completed() {
    return const StatusBadge(
      label: 'COMPLETED',
      type: BadgeType.completed,
    );
  }

  factory StatusBadge.paid() {
    return const StatusBadge(
      label: 'PAID',
      type: BadgeType.paid,
    );
  }

  factory StatusBadge.unpaid() {
    return const StatusBadge(
      label: 'UNPAID',
      type: BadgeType.unpaid,
    );
  }

  factory StatusBadge.category(String category) {
    return StatusBadge(
      label: category.toUpperCase(),
      type: BadgeType.category,
    );
  }

  Color get _backgroundColor {
    switch (type) {
      case BadgeType.inProgress:
        return AppColors.badgeInProgress;
      case BadgeType.completed:
        return AppColors.successGreen;
      case BadgeType.paid:
        return AppColors.successGreen;
      case BadgeType.unpaid:
        return AppColors.errorRed;
      case BadgeType.category:
        return AppColors.primaryOrange;
      case BadgeType.custom:
        return customColor ?? AppColors.textSecondary;
    }
  }

  Color get _textColor {
    return customTextColor ?? AppColors.textOnDark;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: _textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: _textColor,
            ),
          ),
        ],
      ),
    );
  }
}
