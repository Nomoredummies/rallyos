import 'package:flutter/material.dart';

import '../data/data_store.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_service.dart';
import '../models/mock_data.dart';
import '../models/user_role.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'employee_portal_screen.dart';
import 'owner_dashboard_screen.dart';
import 'widgets/language_switch_button.dart';

/// Routes to the correct home based on the email's role.
/// Owner & Manager -> Owner Dashboard. Coach & Shop Staff -> Employee Portal.
void routeAfterLogin(BuildContext context, String email) {
  final store = DataScope.of(context);
  final normalized = email.trim().toLowerCase();

  Employee? matched;
  for (final e in store.employees) {
    if (e.email.toLowerCase() == normalized) {
      matched = e;
      break;
    }
  }

  UserRole role = matched?.role ?? UserRole.owner;
  if (matched == null) {
    for (final user in MockData.demoUsers) {
      if (user.email.toLowerCase() == normalized) {
        role = user.role;
        break;
      }
    }
  }

  if (role == UserRole.owner) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const OwnerDashboardScreen()),
    );
    return;
  }

  // Manager, Coach and Shop Staff all use the role-specific Employee Portal.
  final employee = matched ??
      store.employees.firstWhere(
        (e) => e.role == role,
        orElse: () => store.employees.first,
      );
  Navigator.of(context).pushReplacement(
    MaterialPageRoute(
      builder: (_) => EmployeePortalScreen(employeeId: employee.id),
    ),
  );
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleScope.l10nOf(context);

    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      body: Stack(
        children: [
          const _SubtleBackground(),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: const LanguageSwitchButton(),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.lg,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSpacing.maxAuthWidth,
                        ),
                        child: _LoginCard(l10n: l10n),
                      ),
                    ),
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

class _SubtleBackground extends StatelessWidget {
  const _SubtleBackground();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.surfaceMuted,
        child: Stack(
          children: [
            Positioned(
              top: -120,
              right: -100,
              child: Transform.rotate(
                angle: 0.6,
                child: Container(
                  width: 360,
                  height: 360,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(80),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -140,
              left: -110,
              child: Transform.rotate(
                angle: 0.4,
                child: Container(
                  width: 380,
                  height: 380,
                  decoration: BoxDecoration(
                    color: AppColors.navyMid.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(90),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 140,
              left: -50,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withValues(alpha: 0.03),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyMid.withValues(alpha: 0.08),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
          BoxShadow(
            color: AppColors.navyMid.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xl + AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: const Icon(
                    Icons.sports_tennis,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.appName,
                  style: AppTextStyles.brandTitle(context).copyWith(
                    fontSize: 26,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.welcomeBack,
            style: AppTextStyles.displayMedium(context).copyWith(fontSize: 22),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.signInSubtitle,
            style: AppTextStyles.bodyMedium(context),
          ),
          const SizedBox(height: AppSpacing.xl),
          _LoginForm(l10n: l10n),
          const SizedBox(height: AppSpacing.lg),
          _DemoRolesSection(l10n: l10n),
        ],
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  bool _obscurePassword = true;
  final _emailController = TextEditingController(text: 'owner@rallyclub.com');

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _signIn() {
    routeAfterLogin(context, _emailController.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label: l10n.email),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _emailController,
          decoration: const InputDecoration(
            hintText: 'owner@rallyclub.com',
            prefixIcon: Icon(Icons.mail_outline, size: 20),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: _FieldLabel(label: l10n.password)),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: GestureDetector(
                onTap: () {},
                child: Text(
                  l10n.forgotPassword,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            hintText: '••••••••',
            prefixIcon: const Icon(Icons.lock_outline, size: 20),
            suffixIcon: IconButton(
              splashRadius: 20,
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
                color: AppColors.textTertiary,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        _PrimaryButton(label: l10n.signIn, onPressed: _signIn),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.labelLarge(context).copyWith(
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

class _DemoRolesSection extends StatefulWidget {
  const _DemoRolesSection({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_DemoRolesSection> createState() => _DemoRolesSectionState();
}

class _DemoRolesSectionState extends State<_DemoRolesSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm + 4,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.badge_outlined,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.demoRoles,
                      style: AppTextStyles.labelLarge(context).copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const Icon(
                      Icons.keyboard_arrow_down,
                      size: 20,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 180),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: AppSpacing.md),
                  ...MockData.demoUsers.map(
                    (user) => InkWell(
                      onTap: () => routeAfterLogin(context, user.email),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs + 2,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(
                                color: AppColors.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                '${l10n.roleLabel(user.role)}: ${user.email}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall(context),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward,
                              size: 14,
                              color: AppColors.textTertiary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
