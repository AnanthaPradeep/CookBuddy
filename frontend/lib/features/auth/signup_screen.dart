import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:go_router/go_router.dart";
import "../../core/localization/app_localizations.dart";
import "../../core/theme/app_theme.dart";
import "../region/region_provider.dart";
import "auth_provider.dart";

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key, required this.onLoginTap});

  final VoidCallback onLoginTap;

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _acceptTerms = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final state = ref.watch(authControllerProvider);
    final selectedCountry = ref.watch(selectedCountryProvider);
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
                    t.get("signUp"),
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(color: scheme.onPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t.get("discover"),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(labelText: t.get("name")),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _emailController,
                        decoration: InputDecoration(labelText: t.get("email")),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: t.get("password"),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                        ),
                        obscureText: _obscure,
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _acceptTerms,
                        onChanged: (value) =>
                            setState(() => _acceptTerms = value ?? false),
                        title: Text(t.get("terms")),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                      const SizedBox(height: 12),
                      if (_error != null)
                        Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      if (state.error != null)
                        Text(
                          state.error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      FilledButton(
                        onPressed: state.isLoading
                            ? null
                            : () async {
                                final email = _emailController.text.trim();
                                if (_nameController.text.trim().isEmpty ||
                                    email.isEmpty ||
                                    _passwordController.text.trim().length <
                                        8) {
                                  setState(
                                    () => _error = "Please fill all fields",
                                  );
                                  return;
                                }
                                if (!_acceptTerms) {
                                  setState(
                                    () => _error = "Please accept terms",
                                  );
                                  return;
                                }
                                setState(() => _error = null);
                                await ref
                                    .read(authControllerProvider.notifier)
                                    .signup(
                                      email,
                                      _passwordController.text.trim(),
                                      _nameController.text.trim(),
                                      selectedCountry?.name,
                                    );
                                if (!context.mounted) return;
                                final encoded = Uri.encodeComponent(email);
                                context.push("/verify?email=$encoded");
                              },
                        child: Text(t.get("signUp")),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(t.get("alreadyHaveAccount")),
                          TextButton(
                            onPressed: widget.onLoginTap,
                            child: Text(t.get("signIn")),
                          ),
                        ],
                      ),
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
