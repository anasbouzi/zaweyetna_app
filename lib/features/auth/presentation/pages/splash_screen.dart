import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zaweyetna_app/features/auth/presentation/providers/auth_viewmodel.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, child) {
        if (authViewModel.isLoading == false) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (authViewModel.isAuthenticated) {
              Navigator.of(
                context,
              ).pushReplacementNamed('/home');
            } else {
              Navigator.of(
                context,
              ).pushReplacementNamed('/login');
            }
          });
        }
        return child!;
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.primary,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.school_outlined,
                size: 100,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
              const SizedBox(height: 20),
              Text(
                'تطبيق زاويتنا',
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
              const SizedBox(height: 40),
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
