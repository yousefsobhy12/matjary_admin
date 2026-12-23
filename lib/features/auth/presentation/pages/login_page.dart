import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/core/widgets/brand_mark.dart';
import 'package:matjary_admin/core/widgets/glass.dart';
import 'package:matjary_admin/core/widgets/settings_controls.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  /// Default ON, matching the previous always-persistent session;
  /// replaced by the saved choice once it loads.
  bool _rememberMe = true;

  @override
  void initState() {
    super.initState();
    _prefillRememberedLogin();
  }

  Future<void> _prefillRememberedLogin() async {
    final remembered = await context.read<AuthCubit>().rememberedLogin();
    if (!mounted) return;
    setState(() {
      _rememberMe = remembered.rememberMe;
      final email = remembered.email;
      if (email != null && _emailController.text.isEmpty) {
        _emailController.text = email;
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().signIn(
      email: _emailController.text,
      password: _passwordController.text,
      rememberMe: _rememberMe,
    );
  }

  String? _failureText(AppLocalizations l10n, Failure? failure) {
    return switch (failure) {
      null => null,
      InvalidCredentialsFailure() => l10n.invalidCredentials,
      NetworkFailure() => l10n.networkError,
      NotConfiguredFailure() => l10n.notConfiguredError,
      _ => l10n.genericError,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: GlassSurface(
              radius: 28,
              glow: Theme.of(context).brightness == Brightness.dark,
              padding: const EdgeInsets.all(32),
              child: BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  final failureText = _failureText(l10n, state.failure);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: BrandMark(size: 72)),
                      const SizedBox(height: 20),
                      Text(
                        l10n.loginTitle,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.loginSubtitle,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              textDirection: TextDirection.ltr,
                              decoration: InputDecoration(
                                labelText: l10n.email,
                                prefixIcon: const Icon(Icons.mail_outline),
                              ),
                              validator: (value) {
                                final email = (value ?? '').trim();
                                final valid = RegExp(
                                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                ).hasMatch(email);
                                return valid ? null : l10n.invalidEmail;
                              },
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              autofillHints: const [AutofillHints.password],
                              textDirection: TextDirection.ltr,
                              decoration: InputDecoration(
                                labelText: l10n.password,
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (value) =>
                                  (value == null || value.isEmpty)
                                  ? l10n.passwordRequired
                                  : null,
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: state.isSubmitting
                                  ? null
                                  : () => setState(
                                      () => _rememberMe = !_rememberMe,
                                    ),
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Checkbox(
                                        value: _rememberMe,
                                        onChanged: state.isSubmitting
                                            ? null
                                            : (value) => setState(
                                                () =>
                                                    _rememberMe = value ?? true,
                                              ),
                                        activeColor: colors.primary,
                                        checkColor: colors.onPrimary,
                                        side: BorderSide(
                                          color: colors.glassBorder,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      l10n.rememberMe,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (failureText != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: colors.error.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: colors.error,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        failureText,
                                        style: TextStyle(color: colors.error),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: state.isSubmitting ? null : _submit,
                              child: state.isSubmitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(l10n.signIn),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: state.isSubmitting
                                  ? null
                                  : () => context.read<AuthCubit>().enterDemo(),
                              icon: const Icon(Icons.visibility_outlined),
                              label: Text(l10n.browseAsGuest),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.guestHint,
                              textAlign: TextAlign.center,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      const SettingsControls(),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
