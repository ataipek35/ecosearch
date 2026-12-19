import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_spacing.dart';
import '../core/app_text_styles.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/eco_card.dart';
import '../widgets/icon_badge.dart';
import '../widgets/screen_body.dart';
import 'auth_gate.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _openTab(BuildContext context, int tab) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.home,
      (route) => false,
      arguments: tab,
    );
  }

  Future<void> _signOut(BuildContext context) async {
    await context.read<AuthProvider>().signOut();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Signed out successfully.')),
      );
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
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
                CircleAvatar(
                  radius: 28,
                  backgroundColor: scheme.surfaceContainerHighest,
                  child: Text(
                    user?.initials ?? 'U',
                    style: AppTextStyles.title.copyWith(color: scheme.primary),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.displayName ?? 'EcoSearch User',
                        style: AppTextStyles.title,
                      ),
                      Text(
                        user?.email ?? 'Not signed in',
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        auth.isSignedIn ? 'Signed in' : 'Signed out',
                        style: AppTextStyles.caption.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Your EcoSearch', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm + 4),
          EcoCard(
            outlined: true,
            borderColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Column(
              children: [
                _MenuRow(
                  icon: Icons.favorite_border,
                  label: 'Favorites',
                  onTap: () => _openTab(context, 1),
                ),
                _MenuRow(
                  icon: Icons.history,
                  label: 'Search history',
                  onTap: () => _openTab(context, 2),
                ),
                _MenuRow(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  showDivider: false,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedPillButton(
            label: 'Sign out',
            icon: Icons.logout,
            onPressed: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showDivider;

  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: IconBadge(icon: icon),
          title: Text(label, style: AppTextStyles.cardTitle),
          trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          onTap: onTap,
        ),
        if (showDivider) Divider(height: 1, color: scheme.outline),
      ],
    );
  }
}
