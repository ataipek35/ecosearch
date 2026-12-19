import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_spacing.dart';
import '../core/app_text_styles.dart';
import '../models/history_entry.dart';
import '../providers/history_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/eco_card.dart';
import '../widgets/icon_badge.dart';
import '../widgets/screen_body.dart';
import '../widgets/tab_header.dart';

class HistoryTab extends StatelessWidget {
  static const List<String> _filters = ['All', 'Soap', 'T-shirts', 'Food'];

  const HistoryTab({super.key});

  Future<void> _delete(BuildContext context, HistoryEntry entry) async {
    final ok = await context.read<HistoryProvider>().deleteEntry(entry.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok ? 'Removed "${entry.title}" from history.' : 'Could not delete item.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsProvider>();
    final selected = settings.historyFilter;

    return ScreenBody(
      children: [
        const TabHeader(icon: Icons.history, title: 'History'),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final filter in _filters)
              ChoiceChip(
                label: Text(selected == filter ? '✓ $filter' : filter),
                selected: selected == filter,
                onSelected: (_) => settings.setHistoryFilter(filter),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Consumer<HistoryProvider>(
          builder: (context, history, _) {
            if (history.isLoading) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (history.error != null) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Text(
                      history.error!,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(color: scheme.error),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TonalButton(label: 'Retry', onPressed: history.retry),
                  ],
                ),
              );
            }

            final entries = history.entries
                .where((e) => selected == 'All' || e.category == selected)
                .toList();

            if (entries.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Center(
                  child: Text(
                    selected == 'All'
                        ? 'No search history yet.'
                        : 'No searches in this category.',
                    style: AppTextStyles.body.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            }

            final children = <Widget>[];
            String? lastDay;
            String? lastGroup;
            for (final entry in entries) {
              if (entry.dayLabel != lastDay) {
                lastDay = entry.dayLabel;
                lastGroup = null;
                children.add(
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.md,
                      bottom: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.dayLabel,
                            style: AppTextStyles.title.copyWith(fontSize: 16),
                          ),
                        ),
                        Text(
                          entry.date,
                          style: AppTextStyles.caption.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (entry.group != lastGroup) {
                lastGroup = entry.group;
                children.add(
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.sm,
                      bottom: AppSpacing.sm,
                    ),
                    child: Text(
                      entry.group,
                      style: AppTextStyles.caption.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }
              children.add(
                _HistoryCard(
                  entry: entry,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.results,
                    arguments: entry.query ?? entry.title,
                  ),
                  onDelete: () => _delete(context, entry),
                ),
              );
              children.add(const SizedBox(height: AppSpacing.sm));
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            );
          },
        ),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final HistoryEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _HistoryCard({
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return EcoCard(
      onTap: onTap,
      child: Row(
        children: [
          IconBadge(icon: entry.icon),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle,
                ),
                Text(
                  entry.detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete entry',
            icon: Icon(Icons.delete_outline, color: scheme.onSurfaceVariant),
            onPressed: onDelete,
          ),
          Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
