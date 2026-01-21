import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'data/datasources/billing_mock_datasource.dart';
import 'data/datasources/subscription_local_datasource.dart';
import 'data/repositories/subscription_repository_impl.dart';
import 'domain/usecases/get_subscription_status.dart';
import 'domain/usecases/purchase_subscription.dart';
import 'domain/usecases/has_seen_onboarding.dart';
import 'domain/usecases/set_onboarding_seen.dart';
import 'domain/usecases/get_available_subscriptions.dart';
import 'domain/usecases/delete_subscription.dart';
import 'domain/usecases/reset_onboarding_seen.dart';
import 'presentation/bloc/onboarding/onboarding_bloc.dart';
import 'presentation/bloc/onboarding/onboarding_event.dart';
import 'presentation/bloc/subscription/subscription_bloc.dart';
import 'presentation/bloc/subscription/subscription_event.dart';
import 'presentation/bloc/subscription/subscription_state.dart';
import 'presentation/screens/main/main_screen.dart';
import 'presentation/screens/onboarding/onboarding_screen_1.dart';
import 'presentation/screens/onboarding/onboarding_screen_2.dart';
import 'presentation/screens/paywall/paywall_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Инициализация зависимостей
    final localDatasource = SubscriptionLocalDatasource();
    final billingDatasource = BillingMockDatasource();
    final repository = SubscriptionRepositoryImpl(
      localDatasource: localDatasource,
      billingDatasource: billingDatasource,
    );

    // Создание use cases
    final getSubscriptionStatus = GetSubscriptionStatus(repository);
    final purchaseSubscription = PurchaseSubscription(repository);
    final hasSeenOnboarding = HasSeenOnboarding(repository);
    final setOnboardingSeen = SetOnboardingSeen(repository);
    final getAvailableSubscriptions = GetAvailableSubscriptions(
      billingDatasource,
    );
    final deleteSubscription = DeleteSubscription(repository);
    final resetOnboardingSeen = ResetOnboardingSeen(repository);

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => SubscriptionBloc(
            getSubscriptionStatus: getSubscriptionStatus,
            purchaseSubscription: purchaseSubscription,
            hasSeenOnboarding: hasSeenOnboarding,
            getAvailableSubscriptions: getAvailableSubscriptions,
            deleteSubscription: deleteSubscription,
            resetOnboardingSeen: resetOnboardingSeen,
          )..add(const LoadSubscriptionStatus()),
        ),
        BlocProvider(
          create: (context) =>
              OnboardingBloc(setOnboardingSeen: setOnboardingSeen),
        ),
      ],
      child: MaterialApp(
        title: 'Subscription App',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const AppNavigator(),
      ),
    );
  }
}

class AppNavigator extends StatefulWidget {
  const AppNavigator({super.key});

  @override
  State<AppNavigator> createState() => _AppNavigatorState();
}

class _AppNavigatorState extends State<AppNavigator> {
  int _currentOnboardingPage = 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SubscriptionBloc, SubscriptionState>(
      builder: (context, subscriptionState) {
        // Показываем загрузку пока проверяем статус
        if (subscriptionState is SubscriptionInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (subscriptionState is SubscriptionLoaded) {
          // Если подписка активна, сразу показываем главный экран
          if (subscriptionState.subscription.isActive) {
            return const MainScreen();
          }

          // Если подписка не активна, проверяем онбординг
          if (!subscriptionState.hasSeenOnboarding) {
            // Показываем онбординг
            return _buildOnboardingFlow();
          } else {
            // Если онбординг пройден, но подписки нет - показываем Paywall
            return const PaywallScreen();
          }
        }

        // В случае ошибки показываем главный экран
        return const MainScreen();
      },
    );
  }

  Widget _buildOnboardingFlow() {
    if (_currentOnboardingPage == 0) {
      return OnboardingScreen1(
        onContinue: () {
          setState(() {
            _currentOnboardingPage = 1;
          });
        },
      );
    } else {
      return OnboardingScreen2(
        onContinue: () {
          context.read<OnboardingBloc>().add(const OnboardingCompleted());
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const PaywallScreen()),
          );
        },
      );
    }
  }
}
