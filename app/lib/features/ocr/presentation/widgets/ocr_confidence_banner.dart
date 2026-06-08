import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class OcrConfidenceBanner extends StatelessWidget {
  const OcrConfidenceBanner({super.key, required this.confidence});
  final double confidence;

  @override
  Widget build(BuildContext context) {
    final isHigh = confidence >= 0.8;
    final isMedium = confidence >= 0.5;
    final (color, icon, label) = isHigh
        ? (AppColors.positive, Icons.check_circle_rounded, 'High confidence — review and confirm')
        : isMedium
            ? (AppColors.pending, Icons.warning_rounded, 'Medium confidence — please check amounts')
            : (AppColors.negative, Icons.error_rounded, 'Low confidence — verify all items manually');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: color.withOpacity(0.12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            '${(confidence * 100).round()}%',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
