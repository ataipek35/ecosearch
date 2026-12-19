import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_spacing.dart';
import '../core/app_text_styles.dart';
import '../models/history_entry.dart';
import '../providers/history_provider.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/eco_card.dart';
import '../widgets/icon_badge.dart';
import '../widgets/screen_body.dart';
import '../widgets/tab_header.dart';

class SearchTab extends StatefulWidget {
  final VoidCallback onViewHistory;

  const SearchTab({super.key, required this.onViewHistory});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search([String? presetQuery]) {
    final query = (presetQuery ?? _searchController.text).trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type a product or brand to search.')),
      );
      return;
    }
    context.read<HistoryProvider>().addEntry(HistoryEntry.fromQuery(query));
    Navigator.pushNamed(context, AppRoutes.results, arguments: query);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ScreenBody(
      children: [
        const TabHeader(icon: Icons.eco_outlined, title: 'EcoSearch'),
        const SizedBox(height: AppSpacing.xl * 2),
        TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _search(),
          decoration: InputDecoration(
            hintText: 'Search a product or brand (e.g. oat milk, soap)',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              tooltip: 'Search',
              icon: const Icon(Icons.arrow_forward),
              onPressed: _search,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              borderSide: BorderSide(color: scheme.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              borderSide: BorderSide(color: scheme.primary, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm + 4),
        TonalButton(
          label: 'Scan barcode',
          icon: Icons.qr_code_scanner,
          onPressed: () => Navigator.pushNamed(context, AppRoutes.scan),
        ),
        const SizedBox(height: AppSpacing.xl + AppSpacing.lg),
        Row(
          children: [
            const Expanded(
              child: Text('Recent searches', style: AppTextStyles.title),
            ),
            LinkText(label: 'View history', onPressed: widget.onViewHistory),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Consumer<HistoryProvider>(
          builder: (context, history, _) {
            if (history.isLoading) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (history.error != null) {
              return EcoCard(
                outlined: true,
                child: Column(
                  children: [
                    Text(
                      history.error!,
                      style: AppTextStyles.body.copyWith(color: scheme.error),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TonalButton(label: 'Retry', onPressed: history.retry),
                  ],
                ),
              );
            }
            if (history.entries.isEmpty) {
              return EcoCard(
                outlined: true,
                child: Text(
                  'No recent searches yet. Search for a product or scan a barcode to get started.',
                  style: AppTextStyles.body.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              );
            }

            final recent = history.entries.take(3).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EcoCard(
                  outlined: true,
                  borderColor: scheme.outlineVariant,
                  radius: 18,
                  child: Column(
                    children: [
                      _RecentRow(
                        entry: recent.first,
                        onTap: () => _search(recent.first.query ?? recent.first.title),
                      ),
                      const SizedBox(height: AppSpacing.sm + 4),
                      TonalButton(
                        label: 'Search again',
                        icon: Icons.arrow_forward,
                        onPressed: () =>
                            _search(recent.first.query ?? recent.first.title),
                      ),
                    ],
                  ),
                ),
                for (var i = 1; i < recent.length; i++) ...[
                  const SizedBox(height: AppSpacing.md),
                  _RecentRow(
                    entry: recent[i],
                    onTap: () => _search(recent[i].query ?? recent[i].title),
                  ),
                  if (i < recent.length - 1) const Divider(height: AppSpacing.lg),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _RecentRow extends StatelessWidget {
  final HistoryEntry entry;
  final VoidCallback onTap;

  const _RecentRow({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle,
                ),
                Text(
                  entry.recentDetail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
