import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_spacing.dart';
import '../core/app_text_styles.dart';
import '../models/product.dart';
import '../providers/favorites_provider.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/eco_card.dart';
import '../widgets/product_widgets.dart';
import '../widgets/score_chip.dart';
import '../widgets/tab_header.dart';

class FavoritesTab extends StatelessWidget {
  const FavoritesTab({super.key});

  Future<void> _remove(BuildContext context, Product product) async {
    final provider = context.read<FavoritesProvider>();
    final ok = await provider.removeFavorite(product.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok ? '${product.name} removed' : 'Could not remove ${product.name}',
          ),
          action: ok
              ? SnackBarAction(
                  label: 'Undo',
                  onPressed: () => provider.addFavorite(product),
                )
              : null,
        ),
      );
  }

  Future<void> _editNote(BuildContext context, Product product) async {
    final controller = TextEditingController(text: product.note);
    final savedNote = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Personal note'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'e.g. Available at local market, good refill price',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (savedNote == null || !context.mounted) return;
    final ok = await context
        .read<FavoritesProvider>()
        .updateFavoriteNote(product.id, savedNote);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(ok ? 'Note updated.' : 'Could not update note.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: Consumer<FavoritesProvider>(
            builder: (context, provider, _) {
              final favorites = provider.favorites;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.screenPadding,
                      AppSpacing.sm,
                      AppSpacing.screenPadding,
                      AppSpacing.lg,
                    ),
                    child: TabHeader(
                      icon: Icons.favorite_border,
                      title: 'Favorites',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Saved alternatives',
                            style: AppTextStyles.title,
                          ),
                        ),
                        Text(
                          '${favorites.length} saved',
                          style: AppTextStyles.caption.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: _buildBody(context, provider, favorites, scheme),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    FavoritesProvider provider,
    List<Product> favorites,
    ColorScheme scheme,
  ) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                provider.error!,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: scheme.error),
              ),
              const SizedBox(height: AppSpacing.md),
              TonalButton(label: 'Retry', onPressed: provider.retry),
            ],
          ),
        ),
      );
    }

    if (favorites.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(
            'No saved alternatives yet.\nSave one from a scorecard.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        0,
        AppSpacing.screenPadding,
        AppSpacing.md,
      ),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final product = favorites[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: FavoriteCard(
            key: ValueKey(product.id),
            product: product,
            onRemove: () => _remove(context, product),
            onEditNote: () => _editNote(context, product),
          ),
        );
      },
    );
  }
}

class FavoriteCard extends StatelessWidget {
  final Product product;
  final VoidCallback onRemove;
  final VoidCallback onEditNote;

  const FavoriteCard({
    super.key,
    required this.product,
    required this.onRemove,
    required this.onEditNote,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return EcoCard(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.alternative,
        arguments: product,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductImage(
                asset: product.imageAsset,
                imageUrl: product.imageUrl,
                size: 70,
                height: 92,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        product.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Edit note',
                icon: Icon(Icons.edit_outlined, color: scheme.onSurfaceVariant),
                onPressed: onEditNote,
              ),
              IconButton(
                tooltip: 'Remove from favorites',
                icon: Icon(Icons.favorite, color: scheme.primary),
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          Row(
            children: [
              if (product.score != null) ...[
                ScoreChip(score: product.score!),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Text(
                  'Approx. ${product.carbon} CO₂e · ${product.plastic} plastic',
                  style: AppTextStyles.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (product.note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm + 4,
                vertical: AppSpacing.xs + 2,
              ),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Note: ${product.note}',
                style: AppTextStyles.caption.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
