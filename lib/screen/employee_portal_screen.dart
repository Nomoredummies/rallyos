import 'package:flutter/material.dart';

import '../data/data_store.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_service.dart';
import '../models/mock_data.dart';
import '../services/geo_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'employee_portal_modules.dart';
import 'login_screen.dart';
import 'widgets/dashboard_widgets.dart';
import 'widgets/language_switch_button.dart';

/// Restricted home for Coach / Shop Staff. Shows only the signed-in
/// employee's own attendance and a large clock in/out control.
class EmployeePortalScreen extends StatefulWidget {
  const EmployeePortalScreen({super.key, required this.employeeId});

  final String employeeId;

  @override
  State<EmployeePortalScreen> createState() => _EmployeePortalScreenState();
}

class _EmployeePortalScreenState extends State<EmployeePortalScreen> {
  bool _busy = false;

  Future<void> _startWork(
    DataStore store,
    Employee employee,
    AppLocalizations l10n,
  ) async {
    setState(() => _busy = true);
    final sample = await requestGeoLocation();

    bool onSite;
    String label;
    if (sample.granted &&
        sample.latitude != null &&
        sample.longitude != null) {
      final distance = distanceMeters(
        sample.latitude!,
        sample.longitude!,
        MockData.clubLatitude,
        MockData.clubLongitude,
      );
      onSite = distance <= MockData.clubRadiusMeters;
      label =
          '${sample.latitude!.toStringAsFixed(4)}, ${sample.longitude!.toStringAsFixed(4)} · ${distance.toStringAsFixed(0)}m';
    } else {
      onSite = false;
      label = sample.error == 'unsupported'
          ? l10n.locationUnavailable
          : l10n.locationDenied;
    }

    store.clockIn(employee, onSite: onSite, locationText: label);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.clockedInToast)),
    );
  }

  void _endWork(DataStore store, String employeeId, AppLocalizations l10n) {
    store.clockOut(employeeId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.clockedOutToast)),
    );
  }

  void _signOut() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleScope.l10nOf(context);
    final store = DataScope.of(context);
    final employee = store.employeeById(widget.employeeId);

    if (employee == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final activeRecord = store.activeRecordFor(employee.id);
    final latestRecord = store.latestTodayRecordFor(employee.id);
    final record = activeRecord ?? latestRecord;
    final isWorking = activeRecord != null;
    final workedHours = store.hoursWorkedToday(employee.id);
    final shift = store.todayShiftFor(employee.id);
    final punctuality =
        record != null ? store.punctualityFor(record) : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.myPortal),
        actions: [
          const LanguageSwitchButton(),
          IconButton(
            tooltip: l10n.signOut,
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AppColors.pageGradient),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: AppSpacing.pagePaddingMobile,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProfileCard(
                      l10n: l10n,
                      employee: employee,
                      isWorking: isWorking,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _ShiftCard(l10n: l10n, shift: shift),
                    const SizedBox(height: AppSpacing.md),
                    _InfoGrid(
                      l10n: l10n,
                      workedHours: workedHours,
                      startTime: record?.clockInTime,
                      onSite: record?.onSite,
                      punctuality: punctuality,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _ActionButton(
                      l10n: l10n,
                      isWorking: isWorking,
                      busy: _busy,
                      onStart: () => _startWork(store, employee, l10n),
                      onEnd: () => _endWork(store, employee.id, l10n),
                    ),
                    if (record != null && record.gpsLocationText.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 16, color: AppColors.textTertiary),
                          const SizedBox(width: AppSpacing.xs + 2),
                          Expanded(
                            child: Text(
                              record.gpsLocationText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    RolePortalSection(
                      l10n: l10n,
                      store: store,
                      employee: employee,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.l10n,
    required this.employee,
    required this.isWorking,
  });

  final AppLocalizations l10n;
  final Employee employee;
  final bool isWorking;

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
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                alignment: Alignment.center,
                child: Text(
                  employee.name[0],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.greeting(employee.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleLarge(context).copyWith(
                        color: AppColors.textOnDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.roleLabel(employee.role),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium(context).copyWith(
                        color: AppColors.textOnDarkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 2,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: isWorking ? AppColors.success : AppColors.textOnDarkMuted,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '${l10n.workStatusLabel}: '
                  '${isWorking ? l10n.statusWorking : l10n.statusNotWorking}',
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    color: AppColors.textOnDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShiftCard extends StatelessWidget {
  const _ShiftCard({required this.l10n, required this.shift});

  final AppLocalizations l10n;
  final Shift? shift;

  @override
  Widget build(BuildContext context) {
    final shiftValue = shift == null
        ? l10n.noShiftToday
        : '${l10n.roleLabel(shift!.role)} · ${shift!.time}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: const Icon(Icons.calendar_today_outlined,
                size: 18, color: AppColors.accent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.todayShift, style: AppTextStyles.labelSmall(context)),
                const SizedBox(height: 2),
                Text(
                  shiftValue,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium(context).copyWith(fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({
    required this.l10n,
    required this.workedHours,
    required this.startTime,
    required this.onSite,
    required this.punctuality,
  });

  final AppLocalizations l10n;
  final double workedHours;
  final DateTime? startTime;
  final bool? onSite;
  final ShiftPunctuality? punctuality;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      _InfoTile(
        icon: Icons.login_outlined,
        label: l10n.todayStartTime,
        child: Text(
          startTime == null ? l10n.notClockedIn : formatTime(startTime!),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.titleMedium(context),
        ),
      ),
      _InfoTile(
        icon: Icons.timelapse_outlined,
        label: l10n.todayWorkedHours,
        child: Text(
          l10n.hoursDecimal(workedHours),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.titleMedium(context),
        ),
      ),
      _InfoTile(
        icon: Icons.location_on_outlined,
        label: l10n.gpsStatusLabel,
        child: onSite == null
            ? Text('—', style: AppTextStyles.titleMedium(context))
            : Align(
                alignment: Alignment.centerLeft,
                child: StatusChip(
                  label: l10n.gpsLabel(onSite!),
                  colorKey: onSite! ? 'on site' : 'off site',
                ),
              ),
      ),
      _InfoTile(
        icon: Icons.verified_outlined,
        label: l10n.attendanceStatusLabel,
        child: punctuality == null
            ? Text('—', style: AppTextStyles.titleMedium(context))
            : Align(
                alignment: Alignment.centerLeft,
                child: StatusChip(
                  label: l10n.punctualityLabel(punctuality!),
                  colorKey: _punctualityKey(punctuality!),
                ),
              ),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCols = constraints.maxWidth >= 380;
        if (!twoCols) {
          return Column(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                tiles[i],
                if (i < tiles.length - 1) const SizedBox(height: AppSpacing.sm),
              ],
            ],
          );
        }
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final tile in tiles)
              SizedBox(
                width: (constraints.maxWidth - AppSpacing.sm) / 2,
                child: tile,
              ),
          ],
        );
      },
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.child,
  });

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppColors.cardShadow,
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
          child,
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.l10n,
    required this.isWorking,
    required this.busy,
    required this.onStart,
    required this.onEnd,
  });

  final AppLocalizations l10n;
  final bool isWorking;
  final bool busy;
  final VoidCallback onStart;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    if (busy) {
      return _BigButton(
        color: AppColors.accent,
        onPressed: null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                valueColor: AlwaysStoppedAnimation(Colors.white),
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            Text(l10n.requestingLocation),
          ],
        ),
      );
    }

    if (isWorking) {
      return _BigButton(
        color: AppColors.error,
        onPressed: onEnd,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.stop_rounded, size: 22),
            const SizedBox(width: AppSpacing.sm),
            Text(l10n.endWork),
          ],
        ),
      );
    }

    return _BigButton(
      color: AppColors.accent,
      onPressed: onStart,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.play_arrow_rounded, size: 24),
          const SizedBox(width: AppSpacing.sm),
          Text(l10n.startWork),
        ],
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({
    required this.color,
    required this.onPressed,
    required this.child,
  });

  final Color color;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: color.withValues(alpha: 0.6),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        child: child,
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
