import 'package:flutter/material.dart';

import '../data/data_store.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_service.dart';
import '../models/mock_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'widgets/app_panel.dart';
import 'widgets/dashboard_widgets.dart';
import 'widgets/module_scaffold.dart';

class EmployeeHomeScreen extends StatefulWidget {
  const EmployeeHomeScreen({super.key});

  @override
  State<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends State<EmployeeHomeScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleScope.l10nOf(context);
    final store = DataScope.of(context);
    final employees = store.activeEmployees;

    if (employees.isEmpty) {
      return ModuleScaffold(
        title: l10n.timeClock,
        children: [
          ModulePageHeader(
            title: l10n.timeClock,
            subtitle: l10n.timeClockSubtitle,
          ),
        ],
      );
    }

    // Resolve the selected employee, defaulting to the first active one.
    final selected = employees.firstWhere(
      (e) => e.id == _selectedId,
      orElse: () => employees.first,
    );

    final activeRecord = store.activeRecordFor(selected.id);
    final isWorking = activeRecord != null;
    final latestRecord = store.latestTodayRecordFor(selected.id);
    final workedHours = store.hoursWorkedToday(selected.id);

    return ModuleScaffold(
      title: l10n.timeClock,
      children: [
        ModulePageHeader(
          title: l10n.timeClock,
          subtitle: l10n.timeClockSubtitle,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPanel(
          title: l10n.selectEmployee,
          icon: Icons.badge_outlined,
          child: DropdownButtonFormField<String>(
            value: selected.id,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.formEmployee),
            items: [
              for (final e in employees)
                DropdownMenuItem(
                  value: e.id,
                  child: Text('${e.name} · ${l10n.roleLabel(e.role)}'),
                ),
            ],
            onChanged: (value) => setState(() => _selectedId = value),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _StatusCard(
          l10n: l10n,
          store: store,
          employee: selected,
          isWorking: isWorking,
          activeRecord: activeRecord,
          latestRecord: latestRecord,
          workedHours: workedHours,
        ),
        const SizedBox(height: AppSpacing.md),
        _ClockActions(
          l10n: l10n,
          isWorking: isWorking,
          onStart: () => store.clockIn(selected),
          onEnd: () => store.clockOut(selected.id),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.l10n,
    required this.store,
    required this.employee,
    required this.isWorking,
    required this.activeRecord,
    required this.latestRecord,
    required this.workedHours,
  });

  final AppLocalizations l10n;
  final DataStore store;
  final Employee employee;
  final bool isWorking;
  final ClockRecord? activeRecord;
  final ClockRecord? latestRecord;
  final double workedHours;

  @override
  Widget build(BuildContext context) {
    final record = activeRecord ?? latestRecord;
    final startTime = record?.clockInTime;
    final location = record?.gpsLocationText ?? '';
    final statusColor = isWorking ? AppColors.success : AppColors.textTertiary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(initial: employee.name[0]),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      employee.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleLarge(context),
                    ),
                    Text(
                      l10n.roleLabel(employee.role),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.xs + 1,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Text(
                      isWorking ? l10n.statusWorking : l10n.statusNotWorking,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (record != null) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                StatusChip(
                  label: l10n.punctualityLabel(store.punctualityFor(record)),
                  colorKey: _punctualityKey(store.punctualityFor(record)),
                ),
                StatusChip(
                  label: l10n.gpsLabel(record.onSite),
                  colorKey: record.onSite ? 'on site' : 'off site',
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          _MetricsRow(
            l10n: l10n,
            startTime: startTime,
            workedHours: workedHours,
          ),
          if (location.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 16, color: AppColors.textTertiary),
                const SizedBox(width: AppSpacing.xs + 2),
                Expanded(
                  child: Text(
                    '${l10n.gpsLocation}: $location',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall(context),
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

class _MetricsRow extends StatelessWidget {
  const _MetricsRow({
    required this.l10n,
    required this.startTime,
    required this.workedHours,
  });

  final AppLocalizations l10n;
  final DateTime? startTime;
  final double workedHours;

  @override
  Widget build(BuildContext context) {
    final startMetric = _Metric(
      label: l10n.todayStartTime,
      value: startTime == null ? l10n.noClockInYet : formatTime(startTime!),
      icon: Icons.login_outlined,
    );
    final hoursMetric = _Metric(
      label: l10n.todayWorkedHours,
      value: l10n.hoursDecimal(workedHours),
      icon: Icons.timelapse_outlined,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 360) {
          return Column(
            children: [
              startMetric,
              const SizedBox(height: AppSpacing.md),
              hoursMetric,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: startMetric),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: hoursMetric),
          ],
        );
      },
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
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
            children: [
              Icon(icon, size: 16, color: AppColors.textTertiary),
              const SizedBox(width: AppSpacing.xs + 2),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTextStyles.titleLarge(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClockActions extends StatelessWidget {
  const _ClockActions({
    required this.l10n,
    required this.isWorking,
    required this.onStart,
    required this.onEnd,
  });

  final AppLocalizations l10n;
  final bool isWorking;
  final VoidCallback onStart;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ClockButton(
            label: l10n.startWork,
            icon: Icons.play_arrow_rounded,
            enabled: !isWorking,
            filled: true,
            onPressed: onStart,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _ClockButton(
            label: l10n.endWork,
            icon: Icons.stop_rounded,
            enabled: isWorking,
            filled: false,
            onPressed: onEnd,
          ),
        ),
      ],
    );
  }
}

class _ClockButton extends StatelessWidget {
  const _ClockButton({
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
        Icon(icon, size: 18),
        const SizedBox(width: AppSpacing.xs + 2),
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    );
    const padding = EdgeInsets.symmetric(vertical: 16);

    if (filled) {
      return FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.surfaceMuted,
          disabledForegroundColor: AppColors.textTertiary,
          elevation: 0,
          padding: padding,
          shape: shape,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        child: child,
      );
    }

    return OutlinedButton(
      onPressed: enabled ? onPressed : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.error,
        disabledForegroundColor: AppColors.textTertiary,
        padding: padding,
        shape: shape,
        side: BorderSide(
          color: enabled ? AppColors.error : AppColors.borderLight,
        ),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      child: child,
    );
  }
}
