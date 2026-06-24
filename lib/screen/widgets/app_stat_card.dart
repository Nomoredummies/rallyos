import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

enum StatTrend { positive, neutral, info }

class AppStatCard extends StatelessWidget {
  const AppStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.iconColor,
    this.iconBackgroundColor,
    this.accentBarColor,
    this.trendLabel,
    this.trend = StatTrend.neutral,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final Color? accentBarColor;
  final String? trendLabel;
  final StatTrend trend;

  ({Color color, Color bg, IconData icon}) _trendStyle() {
    switch (trend) {
      case StatTrend.positive:
        return (
          color: AppColors.success,
          bg: AppColors.successBg,
          icon: Icons.trending_up,
        );
      case StatTrend.info:
        return (
          color: AppColors.info,
          bg: AppColors.infoBg,
          icon: Icons.schedule,
        );
      case StatTrend.neutral:
        return (
          color: AppColors.textSecondary,
          bg: AppColors.surfaceMuted,
          icon: Icons.remove,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final barColor = accentBarColor ?? iconColor ?? AppColors.accent;
    final trendStyle = _trendStyle();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppColors.statCardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Stack(
          children: [
            Positioned(
              top: -28,
              right: -28,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: barColor.withValues(alpha: 0.05),
                ),
              ),
            ),
            Padding(
              padding: AppSpacing.statCardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          (iconBackgroundColor ?? AppColors.accentLight),
                          (iconBackgroundColor ?? AppColors.accentLight)
                              .withValues(alpha: 0.55),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(
                        color: barColor.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Icon(icon, size: 23, color: iconColor ?? AppColors.accent),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelLarge(context).copyWith(
                      color: AppColors.textSecondary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.statValue(context).copyWith(
                        fontSize: 30,
                        height: 1.1,
                      ),
                    ),
                  ),
                  if (trendLabel != null) ...[
                    const SizedBox(height: AppSpacing.sm + 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: trendStyle.bg,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(trendStyle.icon, size: 13, color: trendStyle.color),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              trendLabel!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: trendStyle.color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
