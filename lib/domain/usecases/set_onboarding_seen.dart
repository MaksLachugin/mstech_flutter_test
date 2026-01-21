import '../repositories/subscription_repository.dart';

class SetOnboardingSeen {
  final SubscriptionRepository repository;

  SetOnboardingSeen(this.repository);

  Future<void> call() {
    return repository.setOnboardingSeen();
  }
}
