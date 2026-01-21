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
  SubscriptionState? _previousState;

  @override
  void initState() {
    super.initState();
    // Загружаем доступные подписки
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SubscriptionBloc>().add(const LoadAvailableSubscriptions());
    });
  }

  @override
  Widget build(BuildContext context) {
    final subscriptionBloc = context.read<SubscriptionBloc>();

    return Scaffold(
      appBar: AppBar(title: const Text('Выберите подписку')),
      body: BlocListener<SubscriptionBloc, SubscriptionState>(
        listener: (context, state) {
          // Проверяем, что покупка только что завершилась
          // (предыдущее состояние было SubscriptionPurchasing)
          if (state is SubscriptionLoaded &&
              state.subscription.isActive &&
              _previousState is SubscriptionPurchasing) {
            // Если можем вернуться назад (открыто из MainScreen), просто возвращаемся
            // Иначе (открыто из AppNavigator) - навигируем к MainScreen
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop(true);
            } else {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const MainScreen()),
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
          // Сохраняем текущее состояние для следующей проверки
          _previousState = state;
        },
        child: BlocBuilder<SubscriptionBloc, SubscriptionState>(
          builder: (context, state) {
            final availableSubscriptions = state is SubscriptionLoaded
                ? state.availableSubscriptions
                : null;

            // Если подписки еще не загружены, устанавливаем первую по умолчанию
            if (availableSubscriptions != null &&
                availableSubscriptions.isNotEmpty &&
                _selectedType == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _selectedType = availableSubscriptions.first.type;
                  });
                }
              });
            }

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Выберите план подписки',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Получите доступ ко всем премиум функциям',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 32),
                    if (availableSubscriptions == null)
                      const Center(child: CircularProgressIndicator())
                    else
                      ...availableSubscriptions.map((option) {
                        return PaywallSubscriptionCard(
                          type: option.type,
                          isSelected: _selectedType == option.type,
                          onTap: () {
                            setState(() {
                              _selectedType = option.type;
                            });
                          },
                          price: option.price,
                          discount: option.discount,
                        );
                      }),
                    const Spacer(),
                    BlocBuilder<SubscriptionBloc, SubscriptionState>(
                      builder: (context, state) {
                        final isLoading = state is SubscriptionPurchasing;
                        return CustomButton(
                          text: 'Продолжить',
                          onPressed: isLoading || _selectedType == null
                              ? null
                              : () {
                                  subscriptionBloc.add(
                                    PurchaseSubscriptionEvent(_selectedType!),
                                  );
                                },
                          isLoading: isLoading,
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        // Удаляем подписку и сбрасываем статус онбординга
                        subscriptionBloc.add(const DeleteSubscriptionEvent());
                        subscriptionBloc.add(const ResetOnboardingSeenEvent());
                        // Навигируем к MainScreen
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const MainScreen(),
                          ),
                          (route) => false,
                        );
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
            );
          },
        ),
      ),
    );
  }
}
