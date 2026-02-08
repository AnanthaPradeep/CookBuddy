import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/localization/app_localizations.dart";
import "../../core/theme/app_theme.dart";
import "auth_provider.dart";

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _tokenController = TextEditingController();
  final _newPasswordController = TextEditingController();

  String? _resetToken;

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final state = ref.watch(authControllerProvider);
    final visuals = context.appVisuals;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 56, 16, 24),
              decoration: BoxDecoration(
                gradient: visuals.brandGradient,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.get("forgotPassword"),
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(color: scheme.onPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t.get("resetPassword"),
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: scheme.onPrimary),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _emailController,
                        decoration: InputDecoration(labelText: t.get("email")),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: state.isLoading
                            ? null
                            : () async {
                                final token = await ref
                                    .read(authControllerProvider.notifier)
                                    .forgotPassword(
                                      _emailController.text.trim(),
                                    );
                                setState(() => _resetToken = token);
                              },
                        child: Text(t.get("sendReset")),
                      ),
                      if (_resetToken != null) ...[
                        const SizedBox(height: 16),
                        Text("${t.get("resetToken")}: $_resetToken"),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _tokenController,
                          decoration: InputDecoration(
                            labelText: t.get("resetToken"),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _newPasswordController,
                          decoration: InputDecoration(
                            labelText: t.get("newPassword"),
                          ),
                          obscureText: true,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: state.isLoading
                              ? null
                              : () {
                                  ref
                                      .read(authControllerProvider.notifier)
                                      .resetPassword(
                                        _tokenController.text.trim(),
                                        _newPasswordController.text.trim(),
                                      );
                                },
                          child: Text(t.get("resetPassword")),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
