import 'package:equatable/equatable.dart';
import '../../../domain/entities/subscription.dart';
import '../../../data/datasources/billing_mock_datasource.dart';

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
  final List<SubscriptionOption>? availableSubscriptions;

  const SubscriptionLoaded({
    required this.subscription,
    required this.hasSeenOnboarding,
    this.availableSubscriptions,
  });

  SubscriptionLoaded copyWith({
    Subscription? subscription,
    bool? hasSeenOnboarding,
    List<SubscriptionOption>? availableSubscriptions,
  }) {
    return SubscriptionLoaded(
      subscription: subscription ?? this.subscription,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      availableSubscriptions:
          availableSubscriptions ?? this.availableSubscriptions,
    );
  }

  @override
  List<Object?> get props => [
    subscription,
    hasSeenOnboarding,
    availableSubscriptions,
  ];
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
