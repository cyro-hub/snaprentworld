import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:snaprent/core/extensions.dart';
import 'package:snaprent/core/providers/auth_provider.dart';
import 'package:snaprent/core/providers/is_loading_provider.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/btn_widgets/primary_btn.dart';
import 'package:snaprent/widgets/btn_widgets/tertiary_btn.dart';
import 'package:snaprent/widgets/input_widget.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final String? redirectTo;
  const RegisterScreen({super.key, this.redirectTo});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _fullNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(isLoadingProvider);

    final l10n = AppLocalizations.of(context)!;

    final dontHaveAnAccount = '${l10n.dontHaveAnAccount}? ${l10n.login}';

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Image.asset(
                      'assets/lock_logo.png',
                      width: 200,
                      height: 150,
                      fit: BoxFit.contain,
                    ),
                    Text(
                      "${l10n.createAccount}",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 16),
                    textField(
                      controller: _emailController,
                      label: "${l10n.email}",
                      icon: Icons.email,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return '${l10n.enterEmail}';
                        }
                        if (!value.contains('@')) return '${l10n.invalidEmail}';
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    textField(
                      controller: _fullNameController,
                      label: "${l10n.fullName}",
                      icon: Icons.account_balance_sharp,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return '${l10n.enterFullName}';
                        }
                        if (!RegExp(r"^[a-zA-Z '-]+$").hasMatch(value.trim())) {
                          return '${l10n.invalidName}';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    textField(
                      controller: _passwordController,
                      label: "${l10n.password}",
                      icon: Icons.lock,
                      obscure: _obscurePassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.indigo,
                        ),
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '${l10n.enterPassword}';
                        }
                        if (value.length < 6)
                          return '${l10n.minimum6Characters}';
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    PrimaryBtn(
                      text: '${l10n.register}',
                      onPressed: isLoading
                          ? null
                          : () {
                              if (_formKey.currentState!.validate()) {
                                ref
                                    .read(authProvider.notifier)
                                    .register(
                                      _fullNameController.text
                                          .trim()
                                          .capitalize(),
                                      _emailController.text.trim(),
                                      _passwordController.text,redirectTo: widget.redirectTo,
                                    );
                              }
                            },
                    ),
                    const SizedBox(height: 16),
                    Text("${l10n.or}"),
                    const SizedBox(height: 16),
                    TertiaryBtn(
                      text: "${l10n.continueWithGoogle}",
                      icon: Image.asset('assets/google_icon.png', height: 20),
                      onPressed: isLoading
                          ? null
                          : () {
                              ref
                                  .read(authProvider.notifier)
                                  .handleGoogleSignIn(redirectTo: widget.redirectTo);
                            },
                    ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: () {
                        context.push('/login');
                      },
                      child: Text("${dontHaveAnAccount}"),
                    ),
                    const SizedBox(height: 110),
                  ],
                ),
              ),
            ),
          ),
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(child: CircularProgressIndicator()),
            ),
          Positioned(
            top: 40,
            right: 20,
            child: InkWell(
              onTap: () {
                context.go('/home');
              },
              child: const Icon(Icons.home, size: 30, color: Colors.indigo),
            ),
          ),
        ],
      ),
    );
  }
}
