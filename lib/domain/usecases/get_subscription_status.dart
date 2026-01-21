import '../entities/subscription.dart';
import '../repositories/subscription_repository.dart';

class GetSubscriptionStatus {
  final SubscriptionRepository repository;

  GetSubscriptionStatus(this.repository);

  Future<Subscription> call() {
    return repository.getSubscriptionStatus();
  }
}
