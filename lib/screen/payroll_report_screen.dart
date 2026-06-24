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

class PayrollReportScreen extends StatelessWidget {
  const PayrollReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleScope.l10nOf(context);
    final store = DataScope.of(context);

    return ModuleScaffold(
      title: l10n.payrollReport,
      children: [
        ModulePageHeader(
          title: l10n.payrollReport,
          subtitle: l10n.payrollReportSubtitle,
          action: Builder(
            builder: (context) => ModuleActionButton(
              label: l10n.exportCsv,
              icon: Icons.file_download_outlined,
              filled: false,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.exportStarted)),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ResponsiveRow(
          minItemWidth: 220,
          children: [
            AppStatCard(
              label: l10n.totalHours,
              value: l10n.hoursValue(store.totalPayrollHours),
              icon: Icons.schedule_outlined,
              iconBackgroundColor: AppColors.accentSoft,
              iconColor: AppColors.accent,
              accentBarColor: AppColors.accent,
            ),
            AppStatCard(
              label: l10n.coachHours,
              value: l10n.hoursValue(store.coachPayrollHours),
              icon: Icons.sports_tennis,
              iconBackgroundColor: AppColors.purpleLight,
              iconColor: AppColors.purple,
              accentBarColor: AppColors.purple,
            ),
            AppStatCard(
              label: l10n.basePay,
              value: formatCurrency(store.basePay),
              icon: Icons.account_balance_wallet_outlined,
              iconBackgroundColor: AppColors.infoBg,
              iconColor: AppColors.info,
              accentBarColor: AppColors.info,
            ),
            AppStatCard(
              label: l10n.estimatedPayroll,
              value: formatCurrency(store.estimatedPayrollWithOverhead),
              icon: Icons.payments_outlined,
              iconBackgroundColor: AppColors.warningBg,
              iconColor: AppColors.warning,
              accentBarColor: AppColors.warning,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPanel(
          title: l10n.payrollBreakdown,
          icon: Icons.receipt_long_outlined,
          subtitle: l10n.june2026Estimate,
          child: _PayrollTable(
            l10n: l10n,
            entries: store.payrollEntries,
            basePay: store.basePay,
          ),
        ),
      ],
    );
  }
}

class _PayrollTable extends StatelessWidget {
  const _PayrollTable({
    required this.l10n,
    required this.entries,
    required this.basePay,
  });

  final AppLocalizations l10n;
  final List<PayrollEntry> entries;
  final double basePay;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTable = constraints.maxWidth >= 720;

        if (!useTable) {
          return Column(
            children: [
              for (var i = 0; i < entries.length; i++)
                _PayrollMobileRow(
                  l10n: l10n,
                  entry: entries[i],
                  showDivider: i < entries.length - 1,
                ),
            ],
          );
        }

        return Column(
          children: [
            _PayrollHeader(l10n: l10n),
            const Divider(height: AppSpacing.md),
            for (var i = 0; i < entries.length; i++) ...[
              _PayrollRow(l10n: l10n, entry: entries[i]),
              if (i < entries.length - 1) const Divider(height: AppSpacing.md),
            ],
            const Divider(height: AppSpacing.md),
            _PayrollTotalRow(l10n: l10n, basePay: basePay),
          ],
        );
      },
    );
  }
}

class _PayrollHeader extends StatelessWidget {
  const _PayrollHeader({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    Widget cell(String text, int flex, {TextAlign align = TextAlign.left}) =>
        Expanded(
          flex: flex,
          child: Text(
            text,
            textAlign: align,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSmall(context),
          ),
        );

    return Row(
      children: [
        cell(l10n.colName, 3),
        cell(l10n.colRole, 2),
        cell(l10n.colHours, 2, align: TextAlign.right),
        cell(l10n.colRate, 2, align: TextAlign.right),
        cell(l10n.colTotal, 2, align: TextAlign.right),
      ],
    );
  }
}

class _PayrollRow extends StatelessWidget {
  const _PayrollRow({required this.l10n, required this.entry});

  final AppLocalizations l10n;
  final PayrollEntry entry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                AppAvatar(initial: entry.employeeName[0]),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: Text(
                    entry.employeeName,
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
              l10n.roleLabel(entry.role),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium(context),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              l10n.hoursValue(entry.hoursWorked),
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium(context),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              l10n.ratePerHour(formatCurrency(entry.hourlyRate)),
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium(context),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              formatCurrency(entry.estimatedPay),
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleMedium(context).copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _PayrollTotalRow extends StatelessWidget {
  const _PayrollTotalRow({required this.l10n, required this.basePay});

  final AppLocalizations l10n;
  final double basePay;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            flex: 7,
            child: Text(
              l10n.basePay,
              style: AppTextStyles.titleMedium(context),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              formatCurrency(basePay),
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleMedium(context).copyWith(
                color: AppColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PayrollMobileRow extends StatelessWidget {
  const _PayrollMobileRow({
    required this.l10n,
    required this.entry,
    required this.showDivider,
  });

  final AppLocalizations l10n;
  final PayrollEntry entry;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppAvatar(initial: entry.employeeName[0]),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.employeeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium(context).copyWith(
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.roleLabel(entry.role)} · ${l10n.hoursValue(entry.hoursWorked)} · ${l10n.ratePerHour(formatCurrency(entry.hourlyRate))}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                formatCurrency(entry.estimatedPay),
                style: AppTextStyles.titleMedium(context).copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}
