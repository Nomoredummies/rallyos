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

class EmployeeManagementScreen extends StatelessWidget {
  const EmployeeManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleScope.l10nOf(context);
    final store = DataScope.of(context);

    return ModuleScaffold(
      title: l10n.employeeManagement,
      children: [
        ModulePageHeader(
          title: l10n.employeeManagement,
          subtitle: l10n.employeeManagementSubtitle,
          action: Builder(
            builder: (context) => ModuleActionButton(
              label: l10n.addEmployee,
              icon: Icons.person_add_alt_1,
              onPressed: () => _openAddEmployee(context, store, l10n),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ResponsiveRow(
          minItemWidth: 200,
          children: [
            AppStatCard(
              label: l10n.totalStaff,
              value: '${store.totalStaff}',
              icon: Icons.groups_outlined,
              iconBackgroundColor: AppColors.accentSoft,
              iconColor: AppColors.accent,
              accentBarColor: AppColors.accent,
            ),
            AppStatCard(
              label: l10n.activeStaffLabel,
              value: '${store.activeStaffCount}',
              icon: Icons.check_circle_outline,
              iconBackgroundColor: AppColors.successBg,
              iconColor: AppColors.success,
              accentBarColor: AppColors.success,
            ),
            AppStatCard(
              label: l10n.coachesLabel,
              value: '${store.coachCount}',
              icon: Icons.sports_tennis,
              iconBackgroundColor: AppColors.purpleLight,
              iconColor: AppColors.purple,
              accentBarColor: AppColors.purple,
            ),
            AppStatCard(
              label: l10n.shopStaffLabel,
              value: '${store.shopStaffCount}',
              icon: Icons.storefront_outlined,
              iconBackgroundColor: AppColors.warningBg,
              iconColor: AppColors.warning,
              accentBarColor: AppColors.warning,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _SearchFilterBar(l10n: l10n),
        const SizedBox(height: AppSpacing.md),
        AppPanel(
          title: l10n.teamDirectory,
          icon: Icons.badge_outlined,
          trailing: AppPanelBadge(label: '${store.totalStaff}'),
          child: Builder(
            builder: (panelContext) => _EmployeeTable(
              l10n: l10n,
              employees: store.employees,
              onEdit: (e) => _openEditEmployee(panelContext, store, l10n, e),
              onToggleActive: (e) => _toggleActive(panelContext, store, l10n, e),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openAddEmployee(
    BuildContext context,
    DataStore store,
    AppLocalizations l10n,
  ) async {
    final result = await showDialog<_EmployeeFormData>(
      context: context,
      builder: (_) => _EmployeeFormDialog(l10n: l10n),
    );
    if (result == null) return;

    store.addEmployee(
      name: result.name,
      email: result.email,
      role: result.role,
      hourlyRate: result.hourlyRate,
      active: result.active,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.employeeAdded)),
      );
    }
  }

  Future<void> _openEditEmployee(
    BuildContext context,
    DataStore store,
    AppLocalizations l10n,
    Employee employee,
  ) async {
    final result = await showDialog<_EmployeeFormData>(
      context: context,
      builder: (_) => _EmployeeFormDialog(l10n: l10n, initial: employee),
    );
    if (result == null) return;

    store.updateEmployee(
      id: employee.id,
      name: result.name,
      email: result.email,
      role: result.role,
      hourlyRate: result.hourlyRate,
      active: result.active,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.employeeUpdated)),
      );
    }
  }

  void _toggleActive(
    BuildContext context,
    DataStore store,
    AppLocalizations l10n,
    Employee employee,
  ) {
    store.setEmployeeActive(employee.id, !employee.active);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.employeeUpdated)),
    );
  }
}

class _EmployeeFormData {
  const _EmployeeFormData({
    required this.name,
    required this.email,
    required this.role,
    required this.hourlyRate,
    required this.active,
  });

  final String name;
  final String email;
  final UserRole role;
  final double hourlyRate;
  final bool active;
}

class _EmployeeFormDialog extends StatefulWidget {
  const _EmployeeFormDialog({required this.l10n, this.initial});

  final AppLocalizations l10n;
  final Employee? initial;

  @override
  State<_EmployeeFormDialog> createState() => _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends State<_EmployeeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _rateController;
  late UserRole _role;
  late bool _active;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _emailController = TextEditingController(text: initial?.email ?? '');
    _rateController = TextEditingController(
      text: initial == null ? '' : initial.hourlyRate.toStringAsFixed(2),
    );
    _role = initial?.role ?? UserRole.coach;
    _active = initial?.active ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _EmployeeFormData(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        role: _role,
        hourlyRate: double.parse(_rateController.text.trim()),
        active: _active,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return FormDialog(
      title: _isEditing ? l10n.editEmployee : l10n.addEmployee,
      icon: _isEditing ? Icons.edit_outlined : Icons.person_add_alt_1,
      onCancel: () => Navigator.of(context).pop(),
      onSubmit: _submit,
      cancelLabel: l10n.cancel,
      submitLabel: l10n.save,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.formFullName),
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(labelText: l10n.email),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<UserRole>(
              value: _role,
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
            TextFormField(
              controller: _rateController,
              decoration: InputDecoration(
                labelText: l10n.formHourlyRate,
                prefixText: '\$ ',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return l10n.fieldRequired;
                final parsed = double.tryParse(v.trim());
                if (parsed == null || parsed < 0) return l10n.invalidNumber;
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.formActive,
                  style: AppTextStyles.titleMedium(context)),
              value: _active,
              activeColor: AppColors.accent,
              onChanged: (v) => setState(() => _active = v),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchFilterBar extends StatelessWidget {
  const _SearchFilterBar({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final search = ModuleSearchField(hint: l10n.searchEmployees);
        final filter = FilterChipMock(label: l10n.allRoles);

        if (constraints.maxWidth < 480) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              search,
              const SizedBox(height: AppSpacing.sm),
              Align(alignment: Alignment.centerLeft, child: filter),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: search),
            const SizedBox(width: AppSpacing.sm),
            filter,
          ],
        );
      },
    );
  }
}

class _EmployeeTable extends StatelessWidget {
  const _EmployeeTable({
    required this.l10n,
    required this.employees,
    required this.onEdit,
    required this.onToggleActive,
  });

  final AppLocalizations l10n;
  final List<Employee> employees;
  final void Function(Employee) onEdit;
  final void Function(Employee) onToggleActive;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTable = constraints.maxWidth >= 720;

        if (!useTable) {
          return Column(
            children: [
              for (var i = 0; i < employees.length; i++)
                _EmployeeMobileRow(
                  l10n: l10n,
                  employee: employees[i],
                  showDivider: i < employees.length - 1,
                  onEdit: onEdit,
                  onToggleActive: onToggleActive,
                ),
            ],
          );
        }

        return Column(
          children: [
            _TableHeader(l10n: l10n),
            const Divider(height: AppSpacing.md),
            for (var i = 0; i < employees.length; i++) ...[
              _EmployeeTableRow(
                l10n: l10n,
                employee: employees[i],
                onEdit: onEdit,
                onToggleActive: onToggleActive,
              ),
              if (i < employees.length - 1) const Divider(height: AppSpacing.md),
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
        cell(l10n.colRole, 2),
        cell(l10n.colEmail, 3),
        cell(l10n.colRate, 2),
        cell(l10n.colStatus, 2),
        const SizedBox(width: 40),
      ],
    );
  }
}

class _EmployeeTableRow extends StatelessWidget {
  const _EmployeeTableRow({
    required this.l10n,
    required this.employee,
    required this.onEdit,
    required this.onToggleActive,
  });

  final AppLocalizations l10n;
  final Employee employee;
  final void Function(Employee) onEdit;
  final void Function(Employee) onToggleActive;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                AppAvatar(initial: employee.name[0]),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: Text(
                    employee.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMedium(context),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: StatusChip(label: l10n.roleLabel(employee.role)),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              employee.email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium(context),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              l10n.ratePerHour(formatCurrency(employee.hourlyRate)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium(context).copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: StatusPill(active: employee.active, l10n: l10n),
            ),
          ),
          _RowActions(
            l10n: l10n,
            employee: employee,
            onEdit: onEdit,
            onToggleActive: onToggleActive,
          ),
        ],
      ),
    );
  }
}

class _RowActions extends StatelessWidget {
  const _RowActions({
    required this.l10n,
    required this.employee,
    required this.onEdit,
    required this.onToggleActive,
  });

  final AppLocalizations l10n;
  final Employee employee;
  final void Function(Employee) onEdit;
  final void Function(Employee) onToggleActive;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      child: PopupMenuButton<String>(
        icon: const Icon(Icons.more_horiz, color: AppColors.textTertiary),
        tooltip: '',
        onSelected: (value) {
          if (value == 'edit') {
            onEdit(employee);
          } else if (value == 'toggle') {
            onToggleActive(employee);
          }
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                const Icon(Icons.edit_outlined, size: 18),
                const SizedBox(width: AppSpacing.sm),
                Text(l10n.editEmployee),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'toggle',
            child: Row(
              children: [
                Icon(
                  employee.active
                      ? Icons.block_outlined
                      : Icons.check_circle_outline,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(employee.active ? l10n.deactivate : l10n.activate),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmployeeMobileRow extends StatelessWidget {
  const _EmployeeMobileRow({
    required this.l10n,
    required this.employee,
    required this.showDivider,
    required this.onEdit,
    required this.onToggleActive,
  });

  final AppLocalizations l10n;
  final Employee employee;
  final bool showDivider;
  final void Function(Employee) onEdit;
  final void Function(Employee) onToggleActive;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      style: AppTextStyles.titleMedium(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      employee.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall(context),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusChip(label: l10n.roleLabel(employee.role)),
                        StatusPill(active: employee.active, l10n: l10n),
                        Text(
                          l10n.ratePerHour(formatCurrency(employee.hourlyRate)),
                          style: AppTextStyles.bodySmall(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _RowActions(
                l10n: l10n,
                employee: employee,
                onEdit: onEdit,
                onToggleActive: onToggleActive,
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.active, required this.l10n});

  final bool active;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.success : AppColors.textTertiary;
    final bg = active ? AppColors.successBg : AppColors.surfaceMuted;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Flexible(
            child: Text(
              active ? l10n.statusActive : l10n.statusInactive,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
