import 'package:flutter/material.dart';

import '../data/data_store.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_service.dart';
import '../models/mock_data.dart';
import '../models/user_role.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'widgets/app_panel.dart';
import 'widgets/app_stat_card.dart';
import 'widgets/dashboard_widgets.dart';
import 'widgets/form_dialog.dart';
import 'widgets/module_scaffold.dart';

class ShiftManagementScreen extends StatelessWidget {
  const ShiftManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleScope.l10nOf(context);
    final store = DataScope.of(context);
    final daysCovered =
        store.weekDays.where((d) => store.shiftsForDay(d).isNotEmpty).length;

    return ModuleScaffold(
      title: l10n.shiftManagement,
      children: [
        ModulePageHeader(
          title: l10n.shiftManagement,
          subtitle: l10n.shiftManagementSubtitle,
          action: Builder(
            builder: (context) => ModuleActionButton(
              label: l10n.createShift,
              icon: Icons.add,
              onPressed: () => _openCreateShift(context, store, l10n),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ResponsiveRow(
          minItemWidth: 220,
          children: [
            AppStatCard(
              label: l10n.shiftsThisWeek,
              value: '${store.totalWeeklyShifts}',
              icon: Icons.calendar_month_outlined,
              iconBackgroundColor: AppColors.accentSoft,
              iconColor: AppColors.accent,
              accentBarColor: AppColors.accent,
            ),
            AppStatCard(
              label: l10n.staffAssigned,
              value: '${store.assignedStaffCount}',
              icon: Icons.groups_outlined,
              iconBackgroundColor: AppColors.purpleLight,
              iconColor: AppColors.purple,
              accentBarColor: AppColors.purple,
            ),
            AppStatCard(
              label: l10n.daysCovered,
              value: '$daysCovered/7',
              icon: Icons.event_available_outlined,
              iconBackgroundColor: AppColors.successBg,
              iconColor: AppColors.success,
              accentBarColor: AppColors.success,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPanel(
          title: l10n.weeklySchedule,
          icon: Icons.view_week_outlined,
          child: Column(
            children: [
              for (var i = 0; i < store.weekDays.length; i++)
                _DayRow(
                  l10n: l10n,
                  day: store.weekDays[i],
                  shifts: store.shiftsForDay(store.weekDays[i]),
                  showDivider: i < store.weekDays.length - 1,
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppPanel(
          title: l10n.staffCoverage,
          icon: Icons.fact_check_outlined,
          child: _CoverageList(l10n: l10n, shifts: store.shifts),
        ),
      ],
    );
  }

  Future<void> _openCreateShift(
    BuildContext context,
    DataStore store,
    AppLocalizations l10n,
  ) async {
    if (store.activeEmployees.isEmpty) return;

    final result = await showDialog<_NewShift>(
      context: context,
      builder: (_) =>
          _CreateShiftDialog(l10n: l10n, employees: store.activeEmployees),
    );
    if (result == null) return;

    store.addShift(
      staffName: result.staffName,
      day: result.day,
      role: result.role,
      startTime: result.startTime,
      endTime: result.endTime,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.shiftCreated)),
      );
    }
  }
}

class _NewShift {
  const _NewShift({
    required this.staffName,
    required this.day,
    required this.role,
    required this.startTime,
    required this.endTime,
  });

  final String staffName;
  final String day;
  final UserRole role;
  final String startTime;
  final String endTime;
}

class _CreateShiftDialog extends StatefulWidget {
  const _CreateShiftDialog({required this.l10n, required this.employees});

  final AppLocalizations l10n;
  final List<Employee> employees;

  @override
  State<_CreateShiftDialog> createState() => _CreateShiftDialogState();
}

class _CreateShiftDialogState extends State<_CreateShiftDialog> {
  static const _times = [
    '06:00', '07:00', '08:00', '09:00', '10:00', '11:00', '12:00', '13:00',
    '14:00', '15:00', '16:00', '17:00', '18:00', '19:00', '20:00', '21:00',
    '22:00',
  ];

  late Employee _employee;
  late String _day;
  late UserRole _role;
  String _startTime = '08:00';
  String _endTime = '16:00';
  String? _timeError;

  @override
  void initState() {
    super.initState();
    _employee = widget.employees.first;
    _day = MockData.weekDays.first;
    _role = _employee.role;
  }

  void _submit() {
    if (_times.indexOf(_endTime) <= _times.indexOf(_startTime)) {
      setState(() => _timeError = widget.l10n.invalidNumber);
      return;
    }
    Navigator.of(context).pop(
      _NewShift(
        staffName: _employee.name,
        day: _day,
        role: _role,
        startTime: _startTime,
        endTime: _endTime,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return FormDialog(
      title: l10n.createShift,
      icon: Icons.calendar_month_outlined,
      onCancel: () => Navigator.of(context).pop(),
      onSubmit: _submit,
      cancelLabel: l10n.cancel,
      submitLabel: l10n.save,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<Employee>(
            value: _employee,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.formEmployee),
            items: [
              for (final e in widget.employees)
                DropdownMenuItem(value: e, child: Text(e.name)),
            ],
            onChanged: (v) => setState(() {
              if (v != null) {
                _employee = v;
                _role = v.role;
              }
            }),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            value: _day,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.formDay),
            items: [
              for (final d in MockData.weekDays)
                DropdownMenuItem(value: d, child: Text(l10n.dayLabel(d))),
            ],
            onChanged: (v) => setState(() => _day = v ?? _day),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<UserRole>(
            value: _role,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.colRole),
            items: [
              for (final role in UserRole.values)
                DropdownMenuItem(
                  value: role,
                  child: Text(l10n.roleLabel(role)),
                ),
            ],
            onChanged: (v) => setState(() => _role = v ?? _role),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _startTime,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.formStartTime),
                  items: [
                    for (final t in _times)
                      DropdownMenuItem(value: t, child: Text(t)),
                  ],
                  onChanged: (v) => setState(() {
                    _startTime = v ?? _startTime;
                    _timeError = null;
                  }),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _endTime,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.formEndTime),
                  items: [
                    for (final t in _times)
                      DropdownMenuItem(value: t, child: Text(t)),
                  ],
                  onChanged: (v) => setState(() {
                    _endTime = v ?? _endTime;
                    _timeError = null;
                  }),
                ),
              ),
            ],
          ),
          if (_timeError != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _timeError!,
                style: AppTextStyles.bodySmall(context)
                    .copyWith(color: AppColors.error),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.l10n,
    required this.day,
    required this.shifts,
    required this.showDivider,
  });

  final AppLocalizations l10n;
  final String day;
  final List<Shift> shifts;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final dayHeader = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.dayLabel(day), style: AppTextStyles.titleMedium(context)),
        const SizedBox(height: 2),
        Text(l10n.shiftCount(shifts.length),
            style: AppTextStyles.bodySmall(context)),
      ],
    );

    final shiftContent = shifts.isEmpty
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Text(l10n.noShifts, style: AppTextStyles.bodySmall(context)),
          )
        : Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final shift in shifts) _ShiftCard(l10n: l10n, shift: shift),
            ],
          );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 480) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    dayHeader,
                    const SizedBox(height: AppSpacing.sm),
                    shiftContent,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 110, child: dayHeader),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: shiftContent),
                ],
              );
            },
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}

class _ShiftCard extends StatelessWidget {
  const _ShiftCard({required this.l10n, required this.shift});

  final AppLocalizations l10n;
  final Shift shift;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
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
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  shift.staffName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium(context).copyWith(fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(shift.time, style: AppTextStyles.bodySmall(context)),
          const SizedBox(height: AppSpacing.sm),
          StatusChip(label: l10n.roleLabel(shift.role)),
        ],
      ),
    );
  }
}

class _CoverageList extends StatelessWidget {
  const _CoverageList({required this.l10n, required this.shifts});

  final AppLocalizations l10n;
  final List<Shift> shifts;

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final shift in shifts) {
      counts[shift.staffName] = (counts[shift.staffName] ?? 0) + 1;
    }
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxCount =
        entries.isEmpty ? 1 : entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    return Column(
      children: [
        for (var i = 0; i < entries.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    entries[i].key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMedium(context).copyWith(fontSize: 14),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    child: LinearProgressIndicator(
                      value: entries[i].value / maxCount,
                      minHeight: 8,
                      backgroundColor: AppColors.surfaceMuted,
                      valueColor:
                          const AlwaysStoppedAnimation(AppColors.accent),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  l10n.shiftCount(entries[i].value),
                  style: AppTextStyles.bodySmall(context),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
