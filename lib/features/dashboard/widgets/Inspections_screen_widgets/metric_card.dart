import 'package:flutter/material.dart';
import '../../../../../core/theme/app_dimens.dart';
import '../../../../../core/theme/app_text_styles.dart';
import 'card_container.dart';

class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subText;
  final Color subTextColor;
  final IconData icon;
  final Color iconColor;

  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.subText,
    required this.subTextColor,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return CardContainer(
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.labelMd),
              const SizedBox(height: AppDimens.stackGap),
              Text(
                value,
                style: AppTextStyles.headlineLg.copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subText,
                style: AppTextStyles.labelMd.copyWith(
                  color: subTextColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Icon(icon, color: iconColor, size: 24),
          ),
        ],
      ),
    );
  }
}
