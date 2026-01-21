import '../repositories/subscription_repository.dart';

class HasSeenOnboarding {
  final SubscriptionRepository repository;

  HasSeenOnboarding(this.repository);

  Future<bool> call() {
    return repository.hasSeenOnboarding();
  }
}
