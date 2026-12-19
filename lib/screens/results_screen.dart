import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_spacing.dart';
import '../core/app_text_styles.dart';
import '../models/history_entry.dart';
import '../providers/history_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/product_widgets.dart';
import '../widgets/screen_body.dart';
import '../widgets/tab_header.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  static const List<String> _sortOptions = [
    'Highest score',
    'Lowest score',
    'Relevance',
  ];

  final _searchController = TextEditingController();
  bool _initialized = false;
  String _sortBy = 'Highest score';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String && args.trim().isNotEmpty) {
        _searchController.text = args.trim();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.read<ProductProvider>().searchProducts(args.trim());
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _runSearch() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type a product or brand to search.')),
      );
      return;
    }
    context.read<HistoryProvider>().addEntry(HistoryEntry.fromQuery(query));
    context.read<ProductProvider>().searchProducts(query);
  }

  void _openTab(int tab) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.home,
      (route) => false,
      arguments: tab,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: ScreenBody(
        children: [
          const TabHeader(icon: Icons.eco_outlined, title: 'EcoSearch'),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _runSearch(),
            decoration: InputDecoration(
              hintText: 'Search a product or brand',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Search',
                icon: const Icon(Icons.arrow_forward),
                onPressed: _runSearch,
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
          const SizedBox(height: AppSpacing.lg),
          Consumer<ProductProvider>(
            builder: (context, provider, _) {
              if (provider.isSearching) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xl * 2),
                  child: Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: AppSpacing.md),
                        Text('Searching products...'),
                      ],
                    ),
                  ),
                );
              }

              if (provider.searchError != null) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Column(
                    children: [
                      Icon(Icons.cloud_off_outlined, size: 40, color: scheme.error),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        provider.searchError!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(color: scheme.error),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TonalButton(
                        label: 'Retry',
                        onPressed: () => provider.searchProducts(
                          _searchController.text.trim(),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final products = List.of(provider.searchResults);
              if (_sortBy == 'Highest score') {
                products.sort((a, b) => (b.score ?? 0).compareTo(a.score ?? 0));
              } else if (_sortBy == 'Lowest score') {
                products.sort((a, b) => (a.score ?? 0).compareTo(b.score ?? 0));
              }

              if (products.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_outlined,
                        size: 40,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        provider.lastQuery.isEmpty
                            ? 'Enter a product name to search.'
                            : 'No matching products found for "${provider.lastQuery}".',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Matching products',
                          style: AppTextStyles.title,
                        ),
                      ),
                      Text(
                        '${products.length} found',
                        style: AppTextStyles.caption.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final option in _sortOptions)
                        ChoiceChip(
                          label: Text(_sortBy == option ? '✓ $option' : option),
                          selected: _sortBy == option,
                          onSelected: (_) => setState(() => _sortBy = option),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm + 4),
                  for (final product in products) ...[
                    ProductResultCard(
                      product: product,
                      onAnalyze: () => Navigator.pushNamed(
                        context,
                        AppRoutes.analysis,
                        arguments: product,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm + 4),
                  ],
                ],
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: 0,
        onSelected: _openTab,
      ),
    );
  }
}
