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
import 'widgets/language_switch_button.dart';
import 'attendance_screen.dart';
import 'employee_home_screen.dart';
import 'employee_management_screen.dart';
import 'shift_management_screen.dart';
import 'coach_sessions_screen.dart';
import 'shop_tasks_screen.dart';
import 'payroll_report_screen.dart';

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

  static const _desktopBreakpoint = 960.0;
  static const _tabletBreakpoint = 640.0;

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleScope.l10nOf(context);
    final store = DataScope.of(context);
    final staffOnDuty = store.staffOnDuty;
    final pendingTasks = store.pendingShopTasks;
    final payrollEstimate = store.monthlyPayrollEstimate;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.pageGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= _desktopBreakpoint;

              if (isDesktop) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DashboardSidebar(l10n: l10n),
                    Expanded(
                      child: _DashboardMainContent(
                        l10n: l10n,
                        staffOnDuty: staffOnDuty,
                        pendingTasks: pendingTasks,
                        payrollEstimate: payrollEstimate,
                        isDesktop: true,
                        isTablet: true,
                      ),
                    ),
                  ],
                );
              }

              return _DashboardMainContent(
                l10n: l10n,
                staffOnDuty: staffOnDuty,
                pendingTasks: pendingTasks,
                payrollEstimate: payrollEstimate,
                isDesktop: false,
                isTablet: constraints.maxWidth >= _tabletBreakpoint,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DashboardSidebar extends StatelessWidget {
  const _DashboardSidebar({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacing.sidebarWidth,
      decoration: BoxDecoration(
        gradient: AppColors.sidebarGradient,
        border: Border(
          right: BorderSide(color: AppColors.sidebarBorder.withValues(alpha: 0.6)),
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: const Icon(Icons.sports_tennis, color: Colors.white, size: 18),
              ),
              const SizedBox(width: AppSpacing.sm + 4),
              Text(
                l10n.appName,
                style: AppTextStyles.titleMedium(context).copyWith(
                  color: AppColors.textOnDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.ownerDashboard,
            style: AppTextStyles.bodySmall(context).copyWith(
              color: AppColors.textOnDarkMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 4,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Text(
              l10n.clubName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelLarge(context).copyWith(
                color: AppColors.textOnDark,
                letterSpacing: 0,
              ),
            ),
          ),
          const Spacer(),
          const LanguageSwitchButton(onDark: true),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '© RallyOS',
            style: AppTextStyles.bodySmall(context).copyWith(
              color: AppColors.textOnDarkMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardMainContent extends StatelessWidget {
  const _DashboardMainContent({
    required this.l10n,
    required this.staffOnDuty,
    required this.pendingTasks,
    required this.payrollEstimate,
    required this.isDesktop,
    required this.isTablet,
  });

  final AppLocalizations l10n;
  final List<Employee> staffOnDuty;
  final List<ShopTask> pendingTasks;
  final double payrollEstimate;
  final bool isDesktop;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final padding = isTablet ? AppSpacing.pagePadding : AppSpacing.pagePaddingMobile;
    final store = DataScope.of(context);

    return SingleChildScrollView(
      padding: padding,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isDesktop ? double.infinity : AppSpacing.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isDesktop) ...[
                _MobileTopBar(l10n: l10n),
                const SizedBox(height: AppSpacing.md),
              ],
              _HeroHeader(l10n: l10n),
              const SizedBox(height: AppSpacing.lg),
              _KpiRow(
                l10n: l10n,
                staffCount: staffOnDuty.length,
                workHoursToday: store.totalWorkHoursToday,
                sessionCount: store.coachSessions.length,
                payrollEstimate: payrollEstimate,
                isDesktop: isDesktop,
                isTablet: isTablet,
              ),
              const SizedBox(height: AppSpacing.lg),
              _MainContentGrid(
                l10n: l10n,
                staffOnDuty: staffOnDuty,
                pendingTasks: pendingTasks,
                payrollEstimate: payrollEstimate,
                isDesktop: isDesktop,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.manage, style: AppTextStyles.titleLarge(context)),
              const SizedBox(height: AppSpacing.md),
              _NavigationGrid(l10n: l10n, isTablet: isTablet),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileTopBar extends StatelessWidget {
  const _MobileTopBar({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: const Icon(Icons.sports_tennis, color: Colors.white, size: 16),
        ),
        const SizedBox(width: AppSpacing.sm + 4),
        Text(
          l10n.appName,
          style: AppTextStyles.titleMedium(context).copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        const LanguageSwitchButton(),
      ],
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: AppColors.elevatedShadow,
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.goodMorningAlex,
            style: AppTextStyles.displayLarge(context).copyWith(
              color: AppColors.textOnDark,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.dashboardSubtitle(l10n.clubName),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyLarge(context).copyWith(
              color: AppColors.textOnDarkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiRow extends StatelessWidget {
  const _KpiRow({
    required this.l10n,
    required this.staffCount,
    required this.workHoursToday,
    required this.sessionCount,
    required this.payrollEstimate,
    required this.isDesktop,
    required this.isTablet,
  });

  final AppLocalizations l10n;
  final int staffCount;
  final double workHoursToday;
  final int sessionCount;
  final double payrollEstimate;
  final bool isDesktop;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final cards = [
      AppStatCard(
        label: l10n.staffOnDuty,
        value: '$staffCount',
        icon: Icons.people_outline,
        trendLabel: l10n.trendVsYesterday(1),
        trend: StatTrend.positive,
        iconBackgroundColor: AppColors.accentSoft,
        iconColor: AppColors.accent,
        accentBarColor: AppColors.accent,
      ),
      AppStatCard(
        label: l10n.totalWorkHoursToday,
        value: l10n.hoursDecimal(workHoursToday),
        icon: Icons.timelapse_outlined,
        trendLabel: l10n.onSchedule,
        trend: StatTrend.info,
        iconBackgroundColor: AppColors.infoBg,
        iconColor: AppColors.info,
        accentBarColor: AppColors.info,
      ),
      AppStatCard(
        label: l10n.todaysCoachSessions,
        value: '$sessionCount',
        icon: Icons.sports_tennis,
        trendLabel: l10n.onSchedule,
        trend: StatTrend.info,
        iconBackgroundColor: AppColors.successBg,
        iconColor: AppColors.success,
        accentBarColor: AppColors.success,
      ),
      AppStatCard(
        label: l10n.monthlyPayrollEstimate,
        value: formatCurrency(payrollEstimate),
        icon: Icons.payments_outlined,
        trendLabel: l10n.dueThisMonth,
        trend: StatTrend.neutral,
        iconBackgroundColor: AppColors.warningBg,
        iconColor: AppColors.warning,
        accentBarColor: AppColors.warning,
      ),
    ];

    if (isDesktop) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              Expanded(child: cards[i]),
              if (i < cards.length - 1) const SizedBox(width: AppSpacing.md),
            ],
          ],
        ),
      );
    }

    if (isTablet) {
      return Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cards[0]),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: cards[1]),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cards[2]),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: cards[3]),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          cards[i],
          if (i < cards.length - 1) const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _MainContentGrid extends StatelessWidget {
  const _MainContentGrid({
    required this.l10n,
    required this.staffOnDuty,
    required this.pendingTasks,
    required this.payrollEstimate,
    required this.isDesktop,
  });

  final AppLocalizations l10n;
  final List<Employee> staffOnDuty;
  final List<ShopTask> pendingTasks;
  final double payrollEstimate;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final store = DataScope.of(context);
    final clockInRecords = store.todayClockRecords;
    final sessions = store.coachSessions;

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              children: [
                _StaffOnDutyPanel(staff: staffOnDuty, l10n: l10n),
                const SizedBox(height: AppSpacing.md),
                _ClockInRecordsPanel(records: clockInRecords, l10n: l10n),
                const SizedBox(height: AppSpacing.md),
                _CoachSessionsPanel(sessions: sessions, l10n: l10n),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 2,
            child: Column(
              children: [
                _ShopTasksPanel(tasks: pendingTasks, l10n: l10n),
                const SizedBox(height: AppSpacing.md),
                _PayrollPanel(estimate: payrollEstimate, l10n: l10n),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        _StaffOnDutyPanel(staff: staffOnDuty, l10n: l10n),
        const SizedBox(height: AppSpacing.md),
        _ShopTasksPanel(tasks: pendingTasks, l10n: l10n),
        const SizedBox(height: AppSpacing.md),
        _PayrollPanel(estimate: payrollEstimate, l10n: l10n),
        const SizedBox(height: AppSpacing.md),
        _ClockInRecordsPanel(records: clockInRecords, l10n: l10n),
        const SizedBox(height: AppSpacing.md),
        _CoachSessionsPanel(sessions: sessions, l10n: l10n),
      ],
    );
  }
}

class _NavigationGrid extends StatelessWidget {
  const _NavigationGrid({
    required this.l10n,
    required this.isTablet,
  });

  final AppLocalizations l10n;
  final bool isTablet;

  void _navigate(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = isTablet ? 2 : 1;

    final modules = [
      ModuleCard(
        icon: Icons.people_outline,
        label: l10n.employeeManagement,
        description: l10n.employeeManagementDesc,
        accentColor: AppColors.accent,
        onTap: () => _navigate(context, const EmployeeManagementScreen()),
      ),
      ModuleCard(
        icon: Icons.access_time,
        label: l10n.timeClock,
        description: l10n.timeClockDesc,
        accentColor: AppColors.success,
        onTap: () => _navigate(context, const EmployeeHomeScreen()),
      ),
      ModuleCard(
        icon: Icons.fact_check_outlined,
        label: l10n.attendance,
        description: l10n.attendanceDesc,
        accentColor: AppColors.info,
        onTap: () => _navigate(context, const AttendanceScreen()),
      ),
      ModuleCard(
        icon: Icons.schedule_outlined,
        label: l10n.shiftManagement,
        description: l10n.shiftManagementDesc,
        accentColor: AppColors.purple,
        onTap: () => _navigate(context, const ShiftManagementScreen()),
      ),
      ModuleCard(
        icon: Icons.sports_tennis,
        label: l10n.coachSessions,
        description: l10n.coachSessionsDesc,
        accentColor: AppColors.success,
        onTap: () => _navigate(context, const CoachSessionsScreen()),
      ),
      ModuleCard(
        icon: Icons.storefront_outlined,
        label: l10n.shopTasks,
        description: l10n.shopTasksDesc,
        accentColor: AppColors.warning,
        onTap: () => _navigate(context, const ShopTasksScreen()),
      ),
      ModuleCard(
        icon: Icons.payments_outlined,
        label: l10n.payrollReport,
        description: l10n.payrollReportDesc,
        accentColor: AppColors.info,
        onTap: () => _navigate(context, const PayrollReportScreen()),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: modules.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        mainAxisExtent: 132,
      ),
      itemBuilder: (context, index) => modules[index],
    );
  }
}

class _StaffOnDutyPanel extends StatelessWidget {
  const _StaffOnDutyPanel({required this.staff, required this.l10n});

  final List<Employee> staff;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final store = DataScope.of(context);

    return AppPanel(
      title: l10n.staffOnDuty,
      icon: Icons.people_outline,
      trailing: AppPanelBadge(label: l10n.activeCount(staff.length)),
      child: staff.isEmpty
          ? Text(l10n.noStaffOnDuty, style: AppTextStyles.bodyMedium(context))
          : Column(
              children: [
                for (var i = 0; i < staff.length; i++)
                  AppListRow(
                    leading: AppAvatar(initial: staff[i].name[0]),
                    title: staff[i].name,
                    subtitle: l10n.clockedInSubtitle(
                      l10n.roleLabel(staff[i].role),
                      _clockInText(store, staff[i]),
                    ),
                    trailing: const ActiveDot(),
                    showDivider: i < staff.length - 1,
                  ),
              ],
            ),
    );
  }

  String _clockInText(DataStore store, Employee employee) {
    final record = store.activeRecordFor(employee.id);
    if (record != null) return formatTime(record.clockInTime);
    return employee.clockInTime ?? '';
  }
}

class _ClockInRecordsPanel extends StatelessWidget {
  const _ClockInRecordsPanel({required this.records, required this.l10n});

  final List<ClockRecord> records;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final store = DataScope.of(context);

    return AppPanel(
      title: l10n.todaysClockInRecords,
      icon: Icons.access_time,
      child: records.isEmpty
          ? Text(l10n.noRecords, style: AppTextStyles.bodyMedium(context))
          : Column(
              children: [
                for (var i = 0; i < records.length; i++)
                  AppListRow(
                    leading: AppAvatar(initial: records[i].employeeName[0]),
                    title: records[i].employeeName,
                    subtitle: _roleSubtitle(store, records[i]),
                    trailing: StatusChip(
                      label: l10n.punctualityLabel(
                        store.punctualityFor(records[i]),
                      ),
                      colorKey: _punctualityKey(store.punctualityFor(records[i])),
                    ),
                    showDivider: i < records.length - 1,
                  ),
              ],
            ),
    );
  }

  String _roleSubtitle(DataStore store, ClockRecord record) {
    final employee = store.employeeById(record.employeeId);
    final role = employee != null ? '${l10n.roleLabel(employee.role)} · ' : '';
    final out = record.clockOutTime;
    final range = out == null
        ? '${formatTime(record.clockInTime)} – ${l10n.notCheckedOut}'
        : '${formatTime(record.clockInTime)} – ${formatTime(out)}';
    return '$role$range';
  }
}

class _CoachSessionsPanel extends StatelessWidget {
  const _CoachSessionsPanel({required this.sessions, required this.l10n});

  final List<CoachSession> sessions;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      title: l10n.todaysCoachSessions,
      icon: Icons.sports_tennis,
      child: Column(
        children: [
          for (var i = 0; i < sessions.length; i++)
            AppListRow(
              title: l10n.sessionTitle(sessions[i].coachName, sessions[i].memberName),
              subtitle:
                  '${l10n.courtLabel(sessions[i].court)} · ${sessions[i].startTime}–${sessions[i].endTime}',
              trailing: StatusChip(
                label: l10n.statusLabel(sessions[i].status),
                colorKey: sessions[i].status,
              ),
              showDivider: i < sessions.length - 1,
            ),
        ],
      ),
    );
  }
}

class _ShopTasksPanel extends StatelessWidget {
  const _ShopTasksPanel({required this.tasks, required this.l10n});

  final List<ShopTask> tasks;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      title: l10n.pendingShopTasks,
      icon: Icons.storefront_outlined,
      trailing: AppPanelBadge(label: l10n.pendingCount(tasks.length)),
      child: tasks.isEmpty
          ? Text(l10n.noPendingTasks, style: AppTextStyles.bodyMedium(context))
          : Column(
              children: [
                for (var i = 0; i < tasks.length; i++)
                  AppListRow(
                    title: l10n.shopTaskTitle(tasks[i].title),
                    subtitle: l10n.assignedTo(tasks[i].assignedTo),
                    trailing: StatusChip(
                      label: l10n.priorityLabel(tasks[i].priority),
                      colorKey: tasks[i].priority,
                    ),
                    showDivider: i < tasks.length - 1,
                  ),
              ],
            ),
    );
  }
}

class _PayrollPanel extends StatelessWidget {
  const _PayrollPanel({required this.estimate, required this.l10n});

  final double estimate;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      title: l10n.monthlyPayrollEstimate,
      icon: Icons.payments_outlined,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          boxShadow: AppColors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatCurrency(estimate),
                style: AppTextStyles.statValue(context).copyWith(
                  color: Colors.white,
                  fontSize: 32,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.payrollBasedOn(DataScope.of(context).payrollEntries.length),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall(context).copyWith(
                color: Colors.white.withValues(alpha: 0.72),
              ),
            ),
          ],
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
