import '../entities/subscription.dart';

abstract class SubscriptionRepository {
  Future<Subscription> getSubscriptionStatus();
  Future<bool> purchaseSubscription(SubscriptionType type);
  Future<void> deleteSubscription();
  Future<bool> hasSeenOnboarding();
  Future<void> setOnboardingSeen();
  Future<void> resetOnboardingSeen();
}
