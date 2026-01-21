import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/subscription.dart';
import '../../bloc/subscription/subscription_bloc.dart';
import '../../bloc/subscription/subscription_event.dart';
import '../../bloc/subscription/subscription_state.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/paywall_subscription_card.dart';
import '../main/main_screen.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  SubscriptionType? _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = SubscriptionType.month;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Выберите подписку'),
      ),
      body: BlocListener<SubscriptionBloc, SubscriptionState>(
        listener: (context, state) {
          if (state is SubscriptionPurchased) {
            // Если можем вернуться назад (открыто из MainScreen), просто возвращаемся
            // Иначе (открыто из AppNavigator) - навигируем к MainScreen
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop(true);
            } else {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const MainScreen(),
                ),
                (route) => false,
              );
            }
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Подписка успешно активирована!'),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is SubscriptionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Выберите план подписки',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Получите доступ ко всем премиум функциям',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
                const SizedBox(height: 32),
                PaywallSubscriptionCard(
                  type: SubscriptionType.month,
                  isSelected: _selectedType == SubscriptionType.month,
                  onTap: () {
                    setState(() {
                      _selectedType = SubscriptionType.month;
                    });
                  },
                  price: '299 ₽/месяц',
                ),
                PaywallSubscriptionCard(
                  type: SubscriptionType.year,
                  isSelected: _selectedType == SubscriptionType.year,
                  onTap: () {
                    setState(() {
                      _selectedType = SubscriptionType.year;
                    });
                  },
                  price: '2499 ₽/год',
                  discount: '-20%',
                ),
                const Spacer(),
                BlocBuilder<SubscriptionBloc, SubscriptionState>(
                  builder: (context, state) {
                    final isLoading = state is SubscriptionPurchasing;
                    return CustomButton(
                      text: 'Продолжить',
                      onPressed: isLoading || _selectedType == null
                          ? null
                          : () {
                              context.read<SubscriptionBloc>().add(
                                    PurchaseSubscription(_selectedType!),
                                  );
                            },
                      isLoading: isLoading,
                    );
                  },
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    // Если можем вернуться назад (открыто из MainScreen), просто возвращаемся
                    // Иначе (открыто из AppNavigator) - навигируем к MainScreen
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop(false);
                    } else {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => const MainScreen(),
                        ),
                        (route) => false,
                      );
                    }
                  },
                  style: TextButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text(
                    'Продолжить без подписки',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
