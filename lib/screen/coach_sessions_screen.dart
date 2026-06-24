import 'package:flutter/material.dart';

import '../data/data_store.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_service.dart';
import '../models/mock_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'widgets/app_panel.dart';
import 'widgets/app_stat_card.dart';
import 'widgets/dashboard_widgets.dart';
import 'widgets/module_scaffold.dart';

class CoachSessionsScreen extends StatelessWidget {
  const CoachSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleScope.l10nOf(context);
    final store = DataScope.of(context);
    final sessions = store.coachSessions;

    return ModuleScaffold(
      title: l10n.coachSessions,
      children: [
        ModulePageHeader(
          title: l10n.coachSessions,
          subtitle: l10n.coachSessionsSubtitle,
        ),
        const SizedBox(height: AppSpacing.lg),
        ResponsiveRow(
          minItemWidth: 200,
          children: [
            AppStatCard(
              label: l10n.totalSessions,
              value: '${sessions.length}',
              icon: Icons.event_note_outlined,
              iconBackgroundColor: AppColors.accentSoft,
              iconColor: AppColors.accent,
              accentBarColor: AppColors.accent,
            ),
            AppStatCard(
              label: l10n.scheduledLabel,
              value: '${store.sessionCountByStatus('Scheduled')}',
              icon: Icons.schedule,
              iconBackgroundColor: AppColors.infoBg,
              iconColor: AppColors.info,
              accentBarColor: AppColors.info,
            ),
            AppStatCard(
              label: l10n.inProgressLabel,
              value: '${store.sessionCountByStatus('In Progress')}',
              icon: Icons.play_circle_outline,
              iconBackgroundColor: AppColors.warningBg,
              iconColor: AppColors.warning,
              accentBarColor: AppColors.warning,
            ),
            AppStatCard(
              label: l10n.completedLabel,
              value: '${store.sessionCountByStatus('Completed')}',
              icon: Icons.check_circle_outline,
              iconBackgroundColor: AppColors.successBg,
              iconColor: AppColors.success,
              accentBarColor: AppColors.success,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPanel(
          title: l10n.todaysSessions,
          icon: Icons.today_outlined,
          trailing: AppPanelBadge(label: l10n.sessionsToday(sessions.length)),
          child: Column(
            children: [
              for (var i = 0; i < sessions.length; i++) ...[
                _SessionCard(
                  l10n: l10n,
                  session: sessions[i],
                  onStart: () => store.startSession(sessions[i]),
                  onEnd: () => store.endSession(sessions[i]),
                ),
                if (i < sessions.length - 1)
                  const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppPanel(
          title: l10n.coachUtilization,
          icon: Icons.insights_outlined,
          child: _UtilizationList(l10n: l10n, sessionsPerCoach: store.sessionsPerCoach),
        ),
      ],
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.l10n,
    required this.session,
    required this.onStart,
    required this.onEnd,
  });

  final AppLocalizations l10n;
  final CoachSession session;
  final VoidCallback onStart;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final canStart = session.status == 'Scheduled';
    final canEnd = session.status == 'In Progress';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: const Icon(Icons.sports_tennis,
                    color: AppColors.accent, size: 20),
              ),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.sessionTitle(session.coachName, session.memberName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.courtLabel(session.court)} · ${session.startTime} – ${session.endTime}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusChip(
                label: l10n.statusLabel(session.status),
                colorKey: session.status,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          Row(
            children: [
              Expanded(
                child: _SessionButton(
                  label: l10n.start,
                  icon: Icons.play_arrow_rounded,
                  enabled: canStart,
                  filled: true,
                  onPressed: onStart,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _SessionButton(
                  label: l10n.end,
                  icon: Icons.stop_rounded,
                  enabled: canEnd,
                  filled: false,
                  onPressed: onEnd,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SessionButton extends StatelessWidget {
  const _SessionButton({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.filled,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool enabled;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: AppSpacing.xs + 2),
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
    );
    const padding = EdgeInsets.symmetric(vertical: 10);

    if (filled) {
      return FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.surface,
          disabledForegroundColor: AppColors.textTertiary,
          elevation: 0,
          padding: padding,
          shape: shape,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        child: child,
      );
    }

    return OutlinedButton(
      onPressed: enabled ? onPressed : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        disabledForegroundColor: AppColors.textTertiary,
        padding: padding,
        shape: shape,
        side: BorderSide(
          color: enabled ? AppColors.border : AppColors.borderLight,
        ),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      child: child,
    );
  }
}

class _UtilizationList extends StatelessWidget {
  const _UtilizationList({required this.l10n, required this.sessionsPerCoach});

  final AppLocalizations l10n;
  final Map<String, int> sessionsPerCoach;

  @override
  Widget build(BuildContext context) {
    final perCoach = sessionsPerCoach.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxCount = perCoach.isEmpty
        ? 1
        : perCoach.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    return Column(
      children: [
        for (var i = 0; i < perCoach.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    perCoach[i].key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        AppTextStyles.titleMedium(context).copyWith(fontSize: 14),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    child: LinearProgressIndicator(
                      value: perCoach[i].value / maxCount,
                      minHeight: 8,
                      backgroundColor: AppColors.surfaceMuted,
                      valueColor:
                          const AlwaysStoppedAnimation(AppColors.purple),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  l10n.sessionsToday(perCoach[i].value),
                  style: AppTextStyles.bodySmall(context),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
