import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_spacing.dart';
import '../core/app_text_styles.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/eco_card.dart';
import '../widgets/info_banner.dart';
import '../widgets/product_widgets.dart';

enum _StepState { complete, inProgress, upNext }

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  static const List<String> _titles = [
    'Identify product',
    'Estimate carbon & plastic',
    'Find greener alternatives',
  ];

  Product? _product;
  bool _started = false;
  int _stage = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Product) {
        _product = args;
        WidgetsBinding.instance.addPostFrameCallback((_) => _runAnalysis());
      }
    }
  }

  Future<void> _runAnalysis() async {
    final product = _product;
    if (product == null || !mounted) return;

    setState(() => _stage = 1);
    final ok = await context.read<ProductProvider>().analyzeProduct(product);
    if (!mounted) return;

    if (ok) {
      setState(() => _stage = 2);
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.scorecard,
        arguments: product,
      );
    }
  }

  _StepState _stateOf(int step) {
    if (step < _stage) return _StepState.complete;
    if (step == _stage) return _StepState.inProgress;
    return _StepState.upNext;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final provider = context.watch<ProductProvider>();
    final product = _product;

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product analysis')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('No product selected for analysis.'),
                const SizedBox(height: AppSpacing.md),
                TonalButton(
                  label: 'Back to search',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final progress = _stage == 0
        ? 0.30
        : _stage == 1
            ? 0.70
            : 1.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Product analysis')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _IdentifiedHeader(product: product),
                        const SizedBox(height: AppSpacing.md),
                        if (provider.analysisError != null) ...[
                          EcoCard(
                            outlined: true,
                            child: Column(
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  color: scheme.error,
                                  size: 36,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  provider.analysisError!,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.body.copyWith(
                                    color: scheme.error,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                PrimaryButton(
                                  label: 'Retry analysis',
                                  onPressed: _runAnalysis,
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          _ProgressRing(value: progress),
                          const SizedBox(height: AppSpacing.sm + 4),
                          Center(
                            child: Text(
                              'Building your scorecard',
                              style: AppTextStyles.caption.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _StepRow(
                            title: _titles[0],
                            description: '${product.name} · ${product.category}',
                            statusText: 'Complete',
                            state: _StepState.complete,
                          ),
                          _StepRow(
                            title: _titles[1],
                            description:
                                'Carbon: ${product.carbon} · Plastic: ${product.plastic}',
                            statusText:
                                _stage >= 2 ? 'Complete' : 'In progress',
                            state: _stateOf(1),
                          ),
                          _StepRow(
                            title: _titles[2],
                            description:
                                'Querying Open Food Facts for lower-impact alternatives.',
                            statusText: _stage >= 2 ? 'Complete' : 'In progress',
                            state: _stateOf(2),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.sm,
                    AppSpacing.screenPadding,
                    AppSpacing.md,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const InfoBanner(
                        muted: true,
                        icon: Icons.info_outline,
                        text: 'Estimates use retrieved product fields and '
                            'category averages.',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TonalButton(
                        label: 'Cancel analysis',
                        onPressed: () => confirmCancelAnalysis(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IdentifiedHeader extends StatelessWidget {
  final Product product;

  const _IdentifiedHeader({required this.product});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return EcoCard(
      radius: 20,
      child: Row(
        children: [
          ProductImage(
            asset: product.imageAsset,
            imageUrl: product.imageUrl,
            size: 68,
            height: 85,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 14, color: scheme.primary),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          'Product identified',
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 11,
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                ),
                Text(
                  '${product.packaging} · ${product.subtitle}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: scheme.onSurfaceVariant,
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

class _ProgressRing extends StatelessWidget {
  final double value;

  const _ProgressRing({required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SizedBox(
        width: 112,
        height: 112,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 112,
              height: 112,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: value),
                duration: const Duration(milliseconds: 500),
                builder: (context, animated, _) => CircularProgressIndicator(
                  value: animated,
                  strokeWidth: 7,
                  backgroundColor: scheme.secondaryContainer,
                ),
              ),
            ),
            Icon(Icons.manage_search, size: 34, color: scheme.primary),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String title;
  final String description;
  final String statusText;
  final _StepState state;

  const _StepRow({
    required this.title,
    required this.description,
    required this.statusText,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isInProgress = state == _StepState.inProgress;
    final icon = switch (state) {
      _StepState.complete => Icons.check,
      _StepState.inProgress => Icons.autorenew,
      _StepState.upNext => Icons.schedule,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor:
                isInProgress ? scheme.primary : scheme.secondaryContainer,
            child: Icon(
              icon,
              size: 20,
              color: isInProgress ? scheme.onPrimary : scheme.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardTitle),
                Text(
                  description,
                  style: AppTextStyles.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  statusText,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isInProgress
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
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
