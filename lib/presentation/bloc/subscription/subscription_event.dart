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

class PurchaseSubscriptionEvent extends SubscriptionEvent {
  final SubscriptionType type;

  const PurchaseSubscriptionEvent(this.type);

  @override
  List<Object?> get props => [type];
}

class CheckOnboardingStatus extends SubscriptionEvent {
  const CheckOnboardingStatus();
}

class LoadAvailableSubscriptions extends SubscriptionEvent {
  const LoadAvailableSubscriptions();
}

class DeleteSubscriptionEvent extends SubscriptionEvent {
  const DeleteSubscriptionEvent();
}

class ResetOnboardingSeenEvent extends SubscriptionEvent {
  const ResetOnboardingSeenEvent();
}
