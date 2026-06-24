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

enum _AttendanceFilter { all, working, completed, missing }

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  _AttendanceFilter _filter = _AttendanceFilter.all;

  bool _matches(ClockRecord r) {
    switch (_filter) {
      case _AttendanceFilter.all:
        return true;
      case _AttendanceFilter.working:
        return r.status == ClockStatus.working;
      case _AttendanceFilter.completed:
        return r.status == ClockStatus.completed;
      case _AttendanceFilter.missing:
        return r.status == ClockStatus.missingCheckout;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleScope.l10nOf(context);
    final store = DataScope.of(context);
    final records = store.todayClockRecords;
    final visible = records.where(_matches).toList();

    return ModuleScaffold(
      title: l10n.attendance,
      children: [
        ModulePageHeader(
          title: l10n.attendance,
          subtitle: l10n.attendanceSubtitle,
        ),
        const SizedBox(height: AppSpacing.lg),
        ResponsiveRow(
          minItemWidth: 200,
          children: [
            AppStatCard(
              label: l10n.workingNow,
              value: '${store.recordCountByStatus(ClockStatus.working)}',
              icon: Icons.run_circle_outlined,
              iconBackgroundColor: AppColors.warningBg,
              iconColor: AppColors.warning,
              accentBarColor: AppColors.warning,
            ),
            AppStatCard(
              label: l10n.completedToday,
              value: '${store.recordCountByStatus(ClockStatus.completed)}',
              icon: Icons.check_circle_outline,
              iconBackgroundColor: AppColors.successBg,
              iconColor: AppColors.success,
              accentBarColor: AppColors.success,
            ),
            AppStatCard(
              label: l10n.missingCheckouts,
              value:
                  '${store.recordCountByStatus(ClockStatus.missingCheckout)}',
              icon: Icons.error_outline,
              iconBackgroundColor: AppColors.errorBg,
              iconColor: AppColors.error,
              accentBarColor: AppColors.error,
            ),
            AppStatCard(
              label: l10n.totalWorkHoursToday,
              value: l10n.hoursDecimal(store.totalWorkHoursToday),
              icon: Icons.timelapse_outlined,
              iconBackgroundColor: AppColors.accentSoft,
              iconColor: AppColors.accent,
              accentBarColor: AppColors.accent,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _FilterBar(
          l10n: l10n,
          selected: _filter,
          onSelected: (f) => setState(() => _filter = f),
        ),
        const SizedBox(height: AppSpacing.md),
        AppPanel(
          title: l10n.attendance,
          icon: Icons.fact_check_outlined,
          trailing: AppPanelBadge(label: '${visible.length}'),
          child: visible.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Text(
                    l10n.noRecords,
                    style: AppTextStyles.bodyMedium(context),
                  ),
                )
              : _AttendanceTable(l10n: l10n, store: store, records: visible),
        ),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.l10n,
    required this.selected,
    required this.onSelected,
  });

  final AppLocalizations l10n;
  final _AttendanceFilter selected;
  final ValueChanged<_AttendanceFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final options = <(_AttendanceFilter, String)>[
      (_AttendanceFilter.all, l10n.filterAll),
      (_AttendanceFilter.working, l10n.filterWorking),
      (_AttendanceFilter.completed, l10n.filterCompleted),
      (_AttendanceFilter.missing, l10n.filterMissing),
    ];

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (value, label) in options)
          _FilterPill(
            label: label,
            selected: value == selected,
            onTap: () => onSelected(value),
          ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.accent : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.bodyMedium(context).copyWith(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _AttendanceTable extends StatelessWidget {
  const _AttendanceTable({
    required this.l10n,
    required this.store,
    required this.records,
  });

  final AppLocalizations l10n;
  final DataStore store;
  final List<ClockRecord> records;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTable = constraints.maxWidth >= 760;

        if (!useTable) {
          return Column(
            children: [
              for (var i = 0; i < records.length; i++)
                _AttendanceMobileRow(
                  l10n: l10n,
                  store: store,
                  record: records[i],
                  showDivider: i < records.length - 1,
                ),
            ],
          );
        }

        return Column(
          children: [
            _TableHeader(l10n: l10n),
            const Divider(height: AppSpacing.md),
            for (var i = 0; i < records.length; i++) ...[
              _AttendanceRow(l10n: l10n, store: store, record: records[i]),
              if (i < records.length - 1) const Divider(height: AppSpacing.md),
            ],
          ],
        );
      },
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    Widget cell(String text, int flex) => Expanded(
          flex: flex,
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSmall(context),
          ),
        );

    return Row(
      children: [
        cell(l10n.colName, 3),
        cell(l10n.colClockIn, 2),
        cell(l10n.colClockOut, 2),
        cell(l10n.colHours, 2),
        cell(l10n.colStatus, 2),
        cell(l10n.colShift, 2),
      ],
    );
  }
}

String _hoursText(AppLocalizations l10n, DataStore store, ClockRecord r) {
  if (r.status == ClockStatus.missingCheckout) return l10n.notCheckedOut;
  return l10n.hoursDecimal(store.liveHours(r));
}

class _AttendanceRow extends StatelessWidget {
  const _AttendanceRow({
    required this.l10n,
    required this.store,
    required this.record,
  });

  final AppLocalizations l10n;
  final DataStore store;
  final ClockRecord record;

  @override
  Widget build(BuildContext context) {
    final clockOut = record.clockOutTime;
    final punctuality = store.punctualityFor(record);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                AppAvatar(initial: record.employeeName[0]),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: Text(
                    record.employeeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMedium(context).copyWith(
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              formatTime(record.clockInTime),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium(context),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              clockOut == null ? l10n.notCheckedOut : formatTime(clockOut),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium(context),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              _hoursText(l10n, store, record),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium(context),
            ),
          ),
          Expanded(
            flex: 2,
            child: Wrap(
              spacing: AppSpacing.xs + 2,
              runSpacing: AppSpacing.xs,
              children: [
                StatusChip(
                  label: l10n.clockStatusLabel(record.status),
                  colorKey: record.status == ClockStatus.missingCheckout
                      ? 'missing checkout'
                      : record.status.name,
                ),
                StatusChip(
                  label: l10n.gpsLabel(record.onSite),
                  colorKey: record.onSite ? 'on site' : 'off site',
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: StatusChip(
                label: l10n.punctualityLabel(punctuality),
                colorKey: _punctualityKey(punctuality),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceMobileRow extends StatelessWidget {
  const _AttendanceMobileRow({
    required this.l10n,
    required this.store,
    required this.record,
    required this.showDivider,
  });

  final AppLocalizations l10n;
  final DataStore store;
  final ClockRecord record;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final clockOut = record.clockOutTime;
    final punctuality = store.punctualityFor(record);
    final range = clockOut == null
        ? '${formatTime(record.clockInTime)} – ${l10n.notCheckedOut}'
        : '${formatTime(record.clockInTime)} – ${formatTime(clockOut)}';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppAvatar(initial: record.employeeName[0]),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.employeeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium(context).copyWith(
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$range · ${_hoursText(l10n, store, record)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall(context),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        StatusChip(
                          label: l10n.clockStatusLabel(record.status),
                          colorKey: record.status == ClockStatus.missingCheckout
                              ? 'missing checkout'
                              : record.status.name,
                        ),
                        StatusChip(
                          label: l10n.punctualityLabel(punctuality),
                          colorKey: _punctualityKey(punctuality),
                        ),
                        StatusChip(
                          label: l10n.gpsLabel(record.onSite),
                          colorKey: record.onSite ? 'on site' : 'off site',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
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
