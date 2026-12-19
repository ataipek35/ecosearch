import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_spacing.dart';
import '../core/app_text_styles.dart';
import '../providers/history_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/eco_card.dart';
import '../widgets/info_banner.dart';
import '../widgets/screen_body.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmClearHistory(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Clear search history',
      message: 'Your search history will be removed. Favorites are kept.',
      confirmLabel: 'Clear',
      cancelLabel: 'Cancel',
    );
    if (!confirmed || !context.mounted) return;

    final ok = await context.read<HistoryProvider>().clearAll();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'Search history cleared.'
                : 'Could not clear search history. Please try again.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final mode = settings.themeMode;
    final language = settings.language;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ScreenBody(
        children: [
          const Text('App language', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm),
          _GroupCard(
            children: [
              _LanguageOption(
                label: 'English',
                selected: language == 'English',
                onTap: () {
                  settings.setLanguage('English');
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(content: Text('Language saved: English')),
                    );
                },
              ),
              _LanguageOption(
                label: 'Türkçe / Turkish',
                selected: language == 'Türkçe',
                onTap: () {
                  settings.setLanguage('Türkçe');
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(content: Text('Language saved: Türkçe')),
                    );
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Appearance', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm + 4),
          Row(
            children: [
              Expanded(
                child: _ThemeOption(
                  icon: Icons.light_mode_outlined,
                  label: 'Light',
                  selected: mode == ThemeMode.light,
                  onTap: () => settings.setThemeMode(ThemeMode.light),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ThemeOption(
                  icon: Icons.dark_mode_outlined,
                  label: 'Dark',
                  selected: mode == ThemeMode.dark,
                  onTap: () => settings.setThemeMode(ThemeMode.dark),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ThemeOption(
                  icon: Icons.phone_android_outlined,
                  label: 'System',
                  selected: mode == ThemeMode.system,
                  onTap: () => settings.setThemeMode(ThemeMode.system),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Privacy & account data', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm),
          const InfoBanner(
            muted: true,
            icon: Icons.shield_outlined,
            text: 'No photos are collected or stored. Theme and language '
                'preferences are saved locally with Shared Preferences; '
                'favorites and history are linked to your Firebase account.',
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          _GroupCard(
            children: [
              _ClearRow(
                icon: Icons.history,
                title: 'Clear search history',
                subtitle: 'Remove all searches from your account. Keep favorites.',
                onClear: () => _confirmClearHistory(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final List<Widget> children;

  const _GroupCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return EcoCard(
      outlined: true,
      borderColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Column(children: children),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: selected ? scheme.primary : scheme.onSurfaceVariant,
      ),
      title: Text(label, style: AppTextStyles.body),
      trailing: selected
          ? Text(
              'Active',
              style: AppTextStyles.caption.copyWith(color: scheme.primary),
            )
          : null,
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: selected ? scheme.secondaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outline,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(height: AppSpacing.xs),
            Text(
              selected ? '✓ $label' : label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClearRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onClear;

  const _ClearRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: scheme.primary),
      title: Text(title, style: AppTextStyles.cardTitle),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.caption.copyWith(color: scheme.onSurfaceVariant),
      ),
      trailing: LinkText(label: 'Clear', onPressed: onClear),
    );
  }
}
