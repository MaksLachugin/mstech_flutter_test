import 'package:equatable/equatable.dart';
import '../../../domain/entities/subscription.dart';

abstract class SubscriptionState extends Equatable {
  const SubscriptionState();

  @override
  List<Object?> get props => [];
}

class SubscriptionInitial extends SubscriptionState {
  const SubscriptionInitial();
}

class SubscriptionLoaded extends SubscriptionState {
  final Subscription subscription;
  final bool hasSeenOnboarding;

  const SubscriptionLoaded({
    required this.subscription,
    required this.hasSeenOnboarding,
  });

  @override
  List<Object?> get props => [subscription, hasSeenOnboarding];
}

class SubscriptionPurchasing extends SubscriptionState {
  const SubscriptionPurchasing();
}

class SubscriptionPurchased extends SubscriptionState {
  final Subscription subscription;

  const SubscriptionPurchased(this.subscription);

  @override
  List<Object?> get props => [subscription];
}

class SubscriptionError extends SubscriptionState {
  final String message;

  const SubscriptionError(this.message);

  @override
  List<Object?> get props => [message];
}
