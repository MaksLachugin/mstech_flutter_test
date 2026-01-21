import '../repositories/subscription_repository.dart';

class ResetOnboardingSeen {
  final SubscriptionRepository repository;

  ResetOnboardingSeen(this.repository);

  Future<void> call() {
    return repository.resetOnboardingSeen();
  }
}
