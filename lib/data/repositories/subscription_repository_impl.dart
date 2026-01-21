import '../../domain/entities/subscription.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../datasources/subscription_local_datasource.dart';
import '../datasources/billing_mock_datasource.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final SubscriptionLocalDatasource localDatasource;
  final BillingMockDatasource billingDatasource;

  SubscriptionRepositoryImpl({
    required this.localDatasource,
    required this.billingDatasource,
  });

  @override
  Future<Subscription> getSubscriptionStatus() async {
    final hasSubscription = await localDatasource.hasSubscription();
    if (!hasSubscription) {
      return const Subscription(type: SubscriptionType.month, isActive: false);
    }

    final type =
        await localDatasource.getSubscriptionType() ?? SubscriptionType.month;
    final expiryDate = await localDatasource.getSubscriptionExpiry();

    // Проверяем, не истекла ли подписка
    final isActive = expiryDate == null || expiryDate.isAfter(DateTime.now());

    return Subscription(type: type, isActive: isActive, expiryDate: expiryDate);
  }

  @override
  Future<bool> purchaseSubscription(SubscriptionType type) async {
    // Эмулируем покупку через mock datasource
    final success = await billingDatasource.purchaseSubscription(type);

    if (success) {
      // Вычисляем дату окончания подписки
      final now = DateTime.now();
      final expiryDate = type == SubscriptionType.month
          ? now.add(const Duration(days: 30))
          : now.add(const Duration(days: 365));

      // Сохраняем подписку локально
      final subscription = Subscription(
        type: type,
        isActive: true,
        expiryDate: expiryDate,
      );
      await localDatasource.saveSubscription(subscription);
    }

    return success;
  }

  @override
  Future<void> deleteSubscription() async {
    await localDatasource.deleteSubscription();
  }

  @override
  Future<bool> hasSeenOnboarding() async {
    return await localDatasource.hasSeenOnboarding();
  }

  @override
  Future<void> setOnboardingSeen() async {
    await localDatasource.setOnboardingSeen();
  }

  @override
  Future<void> resetOnboardingSeen() async {
    await localDatasource.resetOnboardingSeen();
  }
}
