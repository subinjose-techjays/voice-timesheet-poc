import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ConfidenceBanner extends StatelessWidget {
  final int confidencePercent;
  final VoidCallback? onReRecord;

  const ConfidenceBanner({
    super.key,
    required this.confidencePercent,
    this.onReRecord,
  });

  @override
  Widget build(BuildContext context) {
    final isHighConfidence = confidencePercent >= 80;
    final color = isHighConfidence
        ? const Color(0xFF2D8F4E)
        : const Color(0xFFD4930D);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.1),
            color.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isHighConfidence ? Icons.auto_awesome : Icons.psychology,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Confidence',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  '$confidencePercent%',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          if (!isHighConfidence && onReRecord != null)
            TextButton.icon(
              onPressed: onReRecord,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Re-record'),
              style: TextButton.styleFrom(
                foregroundColor: color,
              ),
            ),
        ],
      ),
    );
  }
}
