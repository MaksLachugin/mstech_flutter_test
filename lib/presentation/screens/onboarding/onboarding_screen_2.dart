import 'package:flutter/material.dart';
import '../../widgets/custom_button.dart';

class OnboardingScreen2 extends StatelessWidget {
  final VoidCallback onContinue;

  const OnboardingScreen2({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Icon(
                Icons.star_outline,
                size: 120,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(height: 32),
              Text(
                'Премиум функции',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Подпишитесь, чтобы получить доступ ко всем премиум функциям и улучшить свой опыт использования приложения.',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _buildFeature(
                context,
                Icons.check_circle,
                'Неограниченный доступ',
              ),
              const SizedBox(height: 12),
              _buildFeature(
                context,
                Icons.check_circle,
                'Приоритетная поддержка',
              ),
              const SizedBox(height: 12),
              _buildFeature(
                context,
                Icons.check_circle,
                'Эксклюзивный контент',
              ),
              const Spacer(),
              CustomButton(text: 'Продолжить', onPressed: onContinue),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeature(BuildContext context, IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).primaryColor),
        const SizedBox(width: 12),
        Text(text, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}
