import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_spacing.dart';
import '../core/app_text_styles.dart';
import '../models/product.dart';
import '../providers/favorites_provider.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/eco_card.dart';
import '../widgets/info_banner.dart';
import '../widgets/product_widgets.dart';
import '../widgets/screen_body.dart';

class AlternativeScreen extends StatelessWidget {
  const AlternativeScreen({super.key});

  Future<void> _toggleFavorite(BuildContext context, Product product) async {
    final provider = context.read<FavoritesProvider>();
    final wasFavorite = provider.isFavorite(product.id);
    final ok = wasFavorite
        ? await provider.removeFavorite(product.id)
        : await provider.addFavorite(product);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            !ok
                ? 'Could not update favorites. Please try again.'
                : wasFavorite
                    ? 'Removed from favorites'
                    : 'Saved to favorites',
          ),
        ),
      );
  }

  Future<void> _editNote(BuildContext context, Product product) async {
    final controller = TextEditingController(text: product.note);
    final newNote = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Personal note'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Add a note for this saved product...',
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

    if (newNote == null || !context.mounted) return;
    final ok = await context
        .read<FavoritesProvider>()
        .updateFavoriteNote(product.id, newNote);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(ok ? 'Note saved.' : 'Could not save note.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is! Product) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product details')),
        body: Center(
          child: TonalButton(
            label: 'Go back',
            onPressed: () => Navigator.pop(context),
          ),
        ),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favProvider = context.watch<FavoritesProvider>();
    final savedCopy = favProvider.getById(args.id);
    final product = savedCopy ?? args;
    final isFavorite = savedCopy != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: ScreenBody(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.recycling, size: 16, color: scheme.primary),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              product.packaging,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.end,
                        children: [
                          Text(
                            '${product.score ?? '-'}',
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 44,
                              fontWeight: FontWeight.w600,
                              color: scheme.primary,
                              height: 1.1,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              '/100',
                              style: AppTextStyles.body.copyWith(
                                color: scheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                ProductImage(
                  asset: product.imageAsset,
                  imageUrl: product.imageUrl,
                  size: 120,
                  height: 120,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(product.name, style: AppTextStyles.headline.copyWith(fontSize: 22)),
          Text(
            product.subtitle,
            style: AppTextStyles.body.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (isFavorite && product.note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            InfoBanner(
              icon: Icons.sticky_note_2_outlined,
              title: 'Your note',
              text: product.note,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          const Text('Impact values', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            ),
            child: Column(
              children: [
                _ValueRow(
                  label: 'Category',
                  value: product.category,
                ),
                _ValueRow(
                  label: 'CO₂e (kg)',
                  value: product.carbon.replaceAll(' kg', ''),
                ),
                _ValueRow(
                  label: 'Plastic',
                  value: product.plastic,
                  showDivider: product.barcode != null,
                ),
                if (product.barcode != null)
                  _ValueRow(
                    label: 'Barcode',
                    value: product.barcode!,
                    showDivider: false,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Data & methodology', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm),
          EcoCard(
            outlined: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.description_outlined, color: scheme.primary),
                    const SizedBox(width: AppSpacing.sm),
                    const Expanded(
                      child: Text(
                        'Open Food Facts · Live REST API',
                        style: AppTextStyles.cardTitle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkWarningBackground
                        : AppColors.lightWarningBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Estimated range',
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkWarningText
                          : AppColors.lightWarningText,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  product.explanation.isNotEmpty
                      ? product.explanation
                      : 'Packaging fields + category averages from retrieved product data.',
                  style: AppTextStyles.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: isFavorite ? 'Saved to favorites' : 'Save to favorites',
            icon: isFavorite ? Icons.favorite : Icons.favorite_border,
            onPressed: () => _toggleFavorite(context, product),
          ),
          if (isFavorite) ...[
            const SizedBox(height: AppSpacing.sm),
            TonalButton(
              label: product.note.isEmpty ? 'Add personal note' : 'Edit personal note',
              icon: Icons.edit_outlined,
              onPressed: () => _editNote(context, product),
            ),
          ],
        ],
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const _ValueRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(bottom: BorderSide(color: scheme.outline))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
