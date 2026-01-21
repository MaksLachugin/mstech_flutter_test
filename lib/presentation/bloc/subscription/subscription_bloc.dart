import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/subscription_repository.dart';
import 'subscription_event.dart';
import 'subscription_state.dart';

class SubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState> {
  final SubscriptionRepository repository;

  SubscriptionBloc({required this.repository}) : super(const SubscriptionInitial()) {
    on<LoadSubscriptionStatus>(_onLoadSubscriptionStatus);
    on<PurchaseSubscription>(_onPurchaseSubscription);
    on<CheckOnboardingStatus>(_onCheckOnboardingStatus);
  }

  Future<void> _onLoadSubscriptionStatus(
    LoadSubscriptionStatus event,
    Emitter<SubscriptionState> emit,
  ) async {
    try {
      final subscription = await repository.getSubscriptionStatus();
      final hasSeenOnboarding = await repository.hasSeenOnboarding();
      emit(SubscriptionLoaded(
        subscription: subscription,
        hasSeenOnboarding: hasSeenOnboarding,
      ));
    } catch (e) {
      emit(SubscriptionError(e.toString()));
    }
  }

  Future<void> _onPurchaseSubscription(
    PurchaseSubscription event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(const SubscriptionPurchasing());
    try {
      final success = await repository.purchaseSubscription(event.type);
      if (success) {
        final subscription = await repository.getSubscriptionStatus();
        emit(SubscriptionPurchased(subscription));
      } else {
        emit(const SubscriptionError('Не удалось приобрести подписку'));
      }
    } catch (e) {
      emit(SubscriptionError(e.toString()));
    }
  }

  Future<void> _onCheckOnboardingStatus(
    CheckOnboardingStatus event,
    Emitter<SubscriptionState> emit,
  ) async {
    try {
      final hasSeenOnboarding = await repository.hasSeenOnboarding();
      final subscription = await repository.getSubscriptionStatus();
      emit(SubscriptionLoaded(
        subscription: subscription,
        hasSeenOnboarding: hasSeenOnboarding,
      ));
    } catch (e) {
      emit(SubscriptionError(e.toString()));
    }
  }
}
