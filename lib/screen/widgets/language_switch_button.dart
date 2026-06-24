import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../l10n/locale_service.dart';

class LanguageSwitchButton extends StatelessWidget {
  const LanguageSwitchButton({super.key, this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final localeService = LocaleScope.of(context);
    final l10n = localeService.l10n;

    final bgColor = onDark
        ? Colors.white.withValues(alpha: 0.08)
        : AppColors.surfaceMuted;
    final borderColor =
        onDark ? Colors.white.withValues(alpha: 0.12) : AppColors.border;
    final textColor =
        onDark ? AppColors.textOnDark : AppColors.textSecondary;
    final iconColor =
        onDark ? AppColors.textOnDarkMuted : AppColors.textSecondary;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: InkWell(
        onTap: localeService.toggleLocale,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + 4,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.language, size: 16, color: iconColor),
              const SizedBox(width: AppSpacing.xs + 2),
              Text(
                l10n.languageButtonLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
