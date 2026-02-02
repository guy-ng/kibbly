import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:go_router/go_router.dart';
import '../routes/app_router.dart';

/// Sign Up redirects to Sign In (phone auth handles both)
class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Phone auth is unified — SignIn handles both sign-up and sign-in
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.go(AppRoutes.signIn);
    });
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
