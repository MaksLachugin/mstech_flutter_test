import 'package:equatable/equatable.dart';
import '../../../domain/entities/subscription.dart';

abstract class SubscriptionEvent extends Equatable {
  const SubscriptionEvent();

  @override
  List<Object?> get props => [];
}

class LoadSubscriptionStatus extends SubscriptionEvent {
  const LoadSubscriptionStatus();
}

class PurchaseSubscription extends SubscriptionEvent {
  final SubscriptionType type;

  const PurchaseSubscription(this.type);

  @override
  List<Object?> get props => [type];
}

class CheckOnboardingStatus extends SubscriptionEvent {
  const CheckOnboardingStatus();
}
