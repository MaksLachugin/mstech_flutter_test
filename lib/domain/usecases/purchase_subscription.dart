import '../entities/subscription.dart';
import '../repositories/subscription_repository.dart';

class PurchaseSubscription {
  final SubscriptionRepository repository;

  PurchaseSubscription(this.repository);

  Future<bool> call(SubscriptionType type) {
    return repository.purchaseSubscription(type);
  }
}
