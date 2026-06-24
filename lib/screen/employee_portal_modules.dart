import 'package:flutter/material.dart';

import '../data/data_store.dart';
import '../l10n/app_localizations.dart';
import '../models/mock_data.dart';
import '../models/user_role.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'attendance_screen.dart';
import 'shift_management_screen.dart';
import 'shop_tasks_screen.dart';
import 'widgets/app_panel.dart';
import 'widgets/dashboard_widgets.dart';

/// Renders the daily work module that matches the employee's role.
class RolePortalSection extends StatelessWidget {
  const RolePortalSection({
    super.key,
    required this.l10n,
    required this.store,
    required this.employee,
  });

  final AppLocalizations l10n;
  final DataStore store;
  final Employee employee;

  @override
  Widget build(BuildContext context) {
    switch (employee.role) {
      case UserRole.coach:
        return CoachModule(l10n: l10n, store: store, employee: employee);
      case UserRole.shopStaff:
        return ShopModule(l10n: l10n, store: store, employee: employee);
      case UserRole.manager:
        return ManagerModule(l10n: l10n, store: store);
      case UserRole.owner:
        return const SizedBox.shrink();
    }
  }
}

// ---------------------------------------------------------------------------
// Coach
// ---------------------------------------------------------------------------
class CoachModule extends StatefulWidget {
  const CoachModule({
    super.key,
    required this.l10n,
    required this.store,
    required this.employee,
  });

  final AppLocalizations l10n;
  final DataStore store;
  final Employee employee;

  @override
  State<CoachModule> createState() => _CoachModuleState();
}

class _CoachModuleState extends State<CoachModule> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final store = widget.store;
    final sessions = store.sessionsForCoach(widget.employee.name);
    final next = store.nextSessionForCoach(widget.employee.name);
    final hours = store.coachHoursToday(widget.employee.name);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPanel(
          title: l10n.coachingToday,
          icon: Icons.sports_tennis,
          trailing: AppPanelBadge(label: l10n.sessionsToday(sessions.length)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CoachHoursRow(l10n: l10n, hours: hours),
              if (next != null) ...[
                const SizedBox(height: AppSpacing.md),
                _NextSessionCard(l10n: l10n, session: next),
              ],
              const SizedBox(height: AppSpacing.md),
              if (sessions.isEmpty)
                Text(l10n.noSessionsToday,
                    style: AppTextStyles.bodyMedium(context))
              else
                for (var i = 0; i < sessions.length; i++) ...[
                  _SessionTile(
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
          title: l10n.coachNote,
          icon: Icons.edit_note_outlined,
          child: TextField(
            controller: _noteController,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(hintText: l10n.coachNoteHint),
          ),
        ),
      ],
    );
  }
}

class _CoachHoursRow extends StatelessWidget {
  const _CoachHoursRow({required this.l10n, required this.hours});

  final AppLocalizations l10n;
  final double hours;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.accentSoft,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: const Icon(Icons.timelapse_outlined,
              size: 18, color: AppColors.accent),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(l10n.coachingHoursToday,
              style: AppTextStyles.bodyMedium(context)),
        ),
        Text(
          l10n.hoursDecimal(hours),
          style: AppTextStyles.titleMedium(context),
        ),
      ],
    );
  }
}

class _NextSessionCard extends StatelessWidget {
  const _NextSessionCard({required this.l10n, required this.session});

  final AppLocalizations l10n;
  final CoachSession session;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.nextSession,
            style: AppTextStyles.labelSmall(context).copyWith(
              color: AppColors.textOnDarkMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${session.startTime} · ${session.memberName}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleMedium(context).copyWith(
              color: AppColors.textOnDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${l10n.sessionTypeLabel(session.sessionType)} · ${l10n.courtLabel(session.court)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall(context).copyWith(
              color: AppColors.textOnDarkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({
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
              SizedBox(
                width: 48,
                child: Text(
                  session.startTime,
                  style: AppTextStyles.titleMedium(context).copyWith(
                    fontSize: 14,
                    color: AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.memberName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppTextStyles.titleMedium(context).copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.sessionTypeLabel(session.sessionType)} · ${l10n.courtLabel(session.court)}',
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
          if (canStart || canEnd) ...[
            const SizedBox(height: AppSpacing.sm + 2),
            Row(
              children: [
                Expanded(
                  child: _MiniButton(
                    label: l10n.start,
                    icon: Icons.play_arrow_rounded,
                    enabled: canStart,
                    filled: true,
                    onPressed: onStart,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _MiniButton(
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
        ],
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({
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

// ---------------------------------------------------------------------------
// Shop staff
// ---------------------------------------------------------------------------
class ShopModule extends StatelessWidget {
  const ShopModule({
    super.key,
    required this.l10n,
    required this.store,
    required this.employee,
  });

  final AppLocalizations l10n;
  final DataStore store;
  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final tasks = store.tasksForEmployee(employee.name);
    final done = tasks.where((t) => t.status == 'Completed').length;
    final progress = tasks.isEmpty ? 0.0 : done / tasks.length;
    final percent = (progress * 100).round();

    // Preserve insertion order of categories.
    final categories = <String>[];
    for (final t in tasks) {
      if (!categories.contains(t.category)) categories.add(t.category);
    }

    return AppPanel(
      title: l10n.shopTasks,
      icon: Icons.checklist_rtl_outlined,
      trailing: AppPanelBadge(label: '$done/${tasks.length}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.taskProgress,
                    style: AppTextStyles.bodyMedium(context)),
              ),
              Text('$percent%', style: AppTextStyles.titleMedium(context)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.surfaceMuted,
              valueColor: const AlwaysStoppedAnimation(AppColors.success),
            ),
          ),
          if (tasks.isNotEmpty && done == tasks.length) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.allTasksDone,
                style: AppTextStyles.bodySmall(context)
                    .copyWith(color: AppColors.success)),
          ],
          const SizedBox(height: AppSpacing.md),
          for (final category in categories) ...[
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.xs,
              ),
              child: Text(
                l10n.categoryLabel(category),
                style: AppTextStyles.labelSmall(context),
              ),
            ),
            for (final task in tasks.where((t) => t.category == category))
              _ShopTaskRow(l10n: l10n, store: store, task: task),
          ],
        ],
      ),
    );
  }
}

class _ShopTaskRow extends StatelessWidget {
  const _ShopTaskRow({
    required this.l10n,
    required this.store,
    required this.task,
  });

  final AppLocalizations l10n;
  final DataStore store;
  final ShopTask task;

  @override
  Widget build(BuildContext context) {
    final done = task.status == 'Completed';

    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      onTap: () => store.setTaskDone(task, !done),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
        child: Row(
          children: [
            Checkbox(
              value: done,
              onChanged: (v) => store.setTaskDone(task, v ?? false),
              activeColor: AppColors.success,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                l10n.shopTaskTitle(task.title),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium(context).copyWith(
                  decoration: done ? TextDecoration.lineThrough : null,
                  color: done ? AppColors.textTertiary : AppColors.textPrimary,
                ),
              ),
            ),
            if (task.dueTime.isNotEmpty) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(task.dueTime, style: AppTextStyles.bodySmall(context)),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Manager
// ---------------------------------------------------------------------------
class ManagerModule extends StatelessWidget {
  const ManagerModule({super.key, required this.l10n, required this.store});

  final AppLocalizations l10n;
  final DataStore store;

  void _navigate(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final working = store.staffOnDuty;
    final alerts = store.attendanceAlertsToday;
    final pending = store.pendingShopTasks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPanel(
          title: l10n.staffWorkingNow,
          icon: Icons.groups_outlined,
          trailing: AppPanelBadge(label: '${working.length}'),
          child: working.isEmpty
              ? Text(l10n.noStaffOnDuty,
                  style: AppTextStyles.bodyMedium(context))
              : Column(
                  children: [
                    for (var i = 0; i < working.length; i++)
                      AppListRow(
                        leading: AppAvatar(initial: working[i].name[0]),
                        title: working[i].name,
                        subtitle: l10n.roleLabel(working[i].role),
                        trailing: const ActiveDot(),
                        showDivider: i < working.length - 1,
                      ),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppPanel(
          title: l10n.attendanceAlerts,
          icon: Icons.warning_amber_outlined,
          trailing: AppPanelBadge(label: '${alerts.length}'),
          child: alerts.isEmpty
              ? Text(l10n.noAttendanceAlerts,
                  style: AppTextStyles.bodyMedium(context))
              : Column(
                  children: [
                    for (var i = 0; i < alerts.length; i++)
                      AppListRow(
                        title: alerts[i].employeeName,
                        subtitle: formatTime(alerts[i].clockInTime),
                        trailing: StatusChip(
                          label: l10n.punctualityLabel(
                            store.punctualityFor(alerts[i]),
                          ),
                          colorKey:
                              _punctualityKey(store.punctualityFor(alerts[i])),
                        ),
                        showDivider: i < alerts.length - 1,
                      ),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppPanel(
          title: l10n.coachingOverview,
          icon: Icons.insights_outlined,
          child: Row(
            children: [
              _OverviewStat(
                label: l10n.scheduledLabel,
                value: store.sessionCountByStatus('Scheduled'),
                color: AppColors.info,
              ),
              _OverviewStat(
                label: l10n.inProgressLabel,
                value: store.sessionCountByStatus('In Progress'),
                color: AppColors.warning,
              ),
              _OverviewStat(
                label: l10n.completedLabel,
                value: store.sessionCountByStatus('Completed'),
                color: AppColors.success,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppPanel(
          title: l10n.pendingShopTasks,
          icon: Icons.storefront_outlined,
          trailing: AppPanelBadge(label: l10n.pendingCount(pending.length)),
          child: pending.isEmpty
              ? Text(l10n.noPendingTasks,
                  style: AppTextStyles.bodyMedium(context))
              : Column(
                  children: [
                    for (var i = 0; i < pending.length; i++)
                      AppListRow(
                        title: l10n.shopTaskTitle(pending[i].title),
                        subtitle: l10n.assignedTo(pending[i].assignedTo),
                        trailing: StatusChip(
                          label: l10n.priorityLabel(pending[i].priority),
                          colorKey: pending[i].priority,
                        ),
                        showDivider: i < pending.length - 1,
                      ),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppPanel(
          title: l10n.quickLinks,
          icon: Icons.link_outlined,
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _QuickLink(
                label: l10n.attendance,
                icon: Icons.fact_check_outlined,
                onTap: () => _navigate(context, const AttendanceScreen()),
              ),
              _QuickLink(
                label: l10n.shiftManagement,
                icon: Icons.calendar_month_outlined,
                onTap: () => _navigate(context, const ShiftManagementScreen()),
              ),
              _QuickLink(
                label: l10n.shopTasks,
                icon: Icons.storefront_outlined,
                onTap: () => _navigate(context, const ShopTasksScreen()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OverviewStat extends StatelessWidget {
  const _OverviewStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: AppTextStyles.titleLarge(context).copyWith(color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall(context),
          ),
        ],
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 2,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.accent),
              const SizedBox(width: AppSpacing.sm),
              Text(
                label,
                style: AppTextStyles.bodyMedium(context)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _punctualityKey(ShiftPunctuality punctuality) {
  switch (punctuality) {
    case ShiftPunctuality.onTime:
      return 'on time';
    case ShiftPunctuality.late:
      return 'late';
    case ShiftPunctuality.veryLate:
      return 'very late';
    case ShiftPunctuality.noShift:
      return 'no shift';
  }
}
