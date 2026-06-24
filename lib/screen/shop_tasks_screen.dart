import 'package:flutter/material.dart';

import '../data/data_store.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_service.dart';
import '../models/mock_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'widgets/dashboard_widgets.dart';
import 'widgets/module_scaffold.dart';

class ShopTasksScreen extends StatelessWidget {
  const ShopTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleScope.l10nOf(context);
    final store = DataScope.of(context);

    final columns = [
      _BoardColumnData(
        title: l10n.boardToDo,
        accent: AppColors.accent,
        tasks: store.tasksByStatus('Pending'),
      ),
      _BoardColumnData(
        title: l10n.boardInProgress,
        accent: AppColors.warning,
        tasks: store.tasksByStatus('In Progress'),
      ),
      _BoardColumnData(
        title: l10n.boardDone,
        accent: AppColors.success,
        tasks: store.tasksByStatus('Completed'),
      ),
    ];

    return ModuleScaffold(
      title: l10n.shopTasks,
      children: [
        ModulePageHeader(
          title: l10n.shopTasks,
          subtitle: l10n.shopTasksSubtitle,
          action: ModuleActionButton(
            label: l10n.newTask,
            icon: Icons.add,
            onPressed: () {},
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 760) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < columns.length; i++) ...[
                    Expanded(
                      child: _BoardColumn(
                        l10n: l10n,
                        data: columns[i],
                        store: store,
                      ),
                    ),
                    if (i < columns.length - 1)
                      const SizedBox(width: AppSpacing.md),
                  ],
                ],
              );
            }
            return Column(
              children: [
                for (var i = 0; i < columns.length; i++) ...[
                  _BoardColumn(l10n: l10n, data: columns[i], store: store),
                  if (i < columns.length - 1)
                    const SizedBox(height: AppSpacing.md),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _BoardColumnData {
  const _BoardColumnData({
    required this.title,
    required this.accent,
    required this.tasks,
  });

  final String title;
  final Color accent;
  final List<ShopTask> tasks;
}

class _BoardColumn extends StatelessWidget {
  const _BoardColumn({
    required this.l10n,
    required this.data,
    required this.store,
  });

  final AppLocalizations l10n;
  final _BoardColumnData data;
  final DataStore store;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: data.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '${data.tasks.length}',
                  style: AppTextStyles.labelSmall(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (data.tasks.isEmpty)
            _EmptyColumn(label: l10n.noTasks)
          else
            for (var i = 0; i < data.tasks.length; i++) ...[
              _TaskCard(
                l10n: l10n,
                task: data.tasks[i],
                onAdvance: data.tasks[i].status == 'Completed'
                    ? null
                    : () => store.advanceTask(data.tasks[i]),
              ),
              if (i < data.tasks.length - 1)
                const SizedBox(height: AppSpacing.sm),
            ],
        ],
      ),
    );
  }
}

class _EmptyColumn extends StatelessWidget {
  const _EmptyColumn({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: AppColors.border,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined,
              color: AppColors.textTertiary, size: 22),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: AppTextStyles.bodySmall(context)),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.l10n,
    required this.task,
    required this.onAdvance,
  });

  final AppLocalizations l10n;
  final ShopTask task;
  final VoidCallback? onAdvance;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: StatusChip(
                    label: l10n.priorityLabel(task.priority),
                    colorKey: task.priority,
                  ),
                ),
              ),
              if (task.dueTime.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.sm),
                const Icon(Icons.schedule,
                    size: 13, color: AppColors.textTertiary),
                const SizedBox(width: 2),
                Text(
                  task.dueTime,
                  style: AppTextStyles.bodySmall(context),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.shopTaskTitle(task.title),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleMedium(context).copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          Row(
            children: [
              _MiniAvatar(initial: task.assignedTo[0]),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  task.assignedTo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall(context),
                ),
              ),
            ],
          ),
          if (onAdvance != null) ...[
            const SizedBox(height: AppSpacing.sm + 2),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onAdvance,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                icon: Icon(
                  task.status == 'Pending'
                      ? Icons.play_arrow_rounded
                      : Icons.check_rounded,
                  size: 16,
                ),
                label: Text(
                  task.status == 'Pending'
                      ? l10n.moveToInProgress
                      : l10n.markAsDone,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniAvatar extends StatelessWidget {
  const _MiniAvatar({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: AppColors.accentLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          color: AppColors.accent,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
