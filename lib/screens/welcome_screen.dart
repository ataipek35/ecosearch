import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../core/app_spacing.dart';
import '../core/app_text_styles.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/info_banner.dart';
import '../widgets/screen_body.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _signInWithGoogle(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.signInWithGoogle();
    if (!context.mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Signed in with Google.')),
        );
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.home,
        (route) => false,
      );
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(auth.errorMessage!)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: ScreenBody(
        children: [
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Icon(Icons.eco_outlined, color: scheme.primary),
              const SizedBox(width: AppSpacing.sm + 4),
              const Text('EcoSearch', style: AppTextStyles.title),
            ],
          ),
          const SizedBox(height: AppSpacing.xl * 2),
          const InfoBanner(
            icon: Icons.search,
            title: 'Discover. Compare. Choose.',
            text: 'Sign in with Google or your EcoSearch account to search '
                'products, sync saved alternatives, and track your history.',
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Welcome to EcoSearch', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.md),
          if (auth.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            OutlinedPillButton(
              label: 'Sign in with Google',
              leading: const Text(
                'G',
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.googleBlue,
                  height: 1,
                ),
              ),
              onPressed: () => _signInWithGoogle(context),
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            PrimaryButton(
              label: 'Login with email',
              icon: Icons.mail_outline,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            TonalButton(
              label: 'Create an account',
              icon: Icons.person_add_alt_1_outlined,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.signup),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Already have an account?',
                style: AppTextStyles.body.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              LinkText(
                label: 'Sign in',
                onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
