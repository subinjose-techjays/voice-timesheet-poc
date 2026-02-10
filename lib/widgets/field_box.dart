import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class FieldBox extends StatelessWidget {
  final String? value;
  final String? hint;
  final Widget? child;
  final VoidCallback? onTap;
  final bool showEditIcon;
  final bool isReadOnly;
  final EdgeInsets? padding;

  const FieldBox({
    super.key,
    this.value,
    this.hint,
    this.child,
    this.onTap,
    this.showEditIcon = true,
    this.isReadOnly = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isReadOnly ? null : onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.whiteBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: child ??
                  Text(
                    value?.isNotEmpty == true ? value! : (hint ?? ''),
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      color: value?.isNotEmpty == true
                          ? AppColors.textPrimary
                          : AppColors.textTertiary,
                    ),
                  ),
            ),
            if (showEditIcon && !isReadOnly)
              Icon(
                Icons.edit_outlined,
                size: 18,
                color: AppColors.textTertiary,
              ),
          ],
        ),
      ),
    );
  }
}

class FieldBoxInput extends StatelessWidget {
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  const FieldBoxInput({
    super.key,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.maxLines = 1,
    this.enabled = true,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        enabled: enabled,
        onChanged: onChanged,
        style: GoogleFonts.outfit(
          fontSize: 16,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.outfit(
            fontSize: 16,
            color: AppColors.textTertiary,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
