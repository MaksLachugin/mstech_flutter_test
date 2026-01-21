import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_subscription_status.dart';
import '../../../domain/usecases/purchase_subscription.dart';
import '../../../domain/usecases/has_seen_onboarding.dart';
import '../../../domain/usecases/get_available_subscriptions.dart';
import '../../../domain/usecases/delete_subscription.dart';
import '../../../domain/usecases/reset_onboarding_seen.dart';
import 'subscription_event.dart';
import 'subscription_state.dart';

class SubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState> {
  final GetSubscriptionStatus getSubscriptionStatus;
  final PurchaseSubscription purchaseSubscription;
  final HasSeenOnboarding hasSeenOnboarding;
  final GetAvailableSubscriptions getAvailableSubscriptions;
  final DeleteSubscription deleteSubscription;
  final ResetOnboardingSeen resetOnboardingSeen;

  SubscriptionBloc({
    required this.getSubscriptionStatus,
    required this.purchaseSubscription,
    required this.hasSeenOnboarding,
    required this.getAvailableSubscriptions,
    required this.deleteSubscription,
    required this.resetOnboardingSeen,
  }) : super(const SubscriptionInitial()) {
    on<LoadSubscriptionStatus>(_onLoadSubscriptionStatus);
    on<PurchaseSubscriptionEvent>(_onPurchaseSubscription);
    on<CheckOnboardingStatus>(_onCheckOnboardingStatus);
    on<LoadAvailableSubscriptions>(_onLoadAvailableSubscriptions);
    on<DeleteSubscriptionEvent>(_onDeleteSubscription);
    on<ResetOnboardingSeenEvent>(_onResetOnboardingSeen);
  }

  Future<void> _onLoadSubscriptionStatus(
    LoadSubscriptionStatus event,
    Emitter<SubscriptionState> emit,
  ) async {
    try {
      final subscription = await getSubscriptionStatus();
      final hasSeenOnboardingResult = await hasSeenOnboarding();
      emit(
        SubscriptionLoaded(
          subscription: subscription,
          hasSeenOnboarding: hasSeenOnboardingResult,
        ),
      );
    } catch (e) {
      emit(SubscriptionError(e.toString()));
    }
  }

  Future<void> _onPurchaseSubscription(
    PurchaseSubscriptionEvent event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(const SubscriptionPurchasing());
    try {
      final success = await purchaseSubscription(event.type);
      if (success) {
        final subscription = await getSubscriptionStatus();
        final hasSeenOnboardingResult = await hasSeenOnboarding();
        // Эмитим SubscriptionLoaded вместо SubscriptionPurchased,
        // чтобы MainScreen мог сразу отобразить данные
        emit(
          SubscriptionLoaded(
            subscription: subscription,
            hasSeenOnboarding: hasSeenOnboardingResult,
          ),
        );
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
      final hasSeenOnboardingResult = await hasSeenOnboarding();
      final subscription = await getSubscriptionStatus();
      emit(
        SubscriptionLoaded(
          subscription: subscription,
          hasSeenOnboarding: hasSeenOnboardingResult,
        ),
      );
    } catch (e) {
      emit(SubscriptionError(e.toString()));
    }
  }

  Future<void> _onLoadAvailableSubscriptions(
    LoadAvailableSubscriptions event,
    Emitter<SubscriptionState> emit,
  ) async {
    try {
      final subscriptions = await getAvailableSubscriptions();
      if (state is SubscriptionLoaded) {
        emit(
          (state as SubscriptionLoaded).copyWith(
            availableSubscriptions: subscriptions,
          ),
        );
      } else {
        final subscription = await getSubscriptionStatus();
        final hasSeenOnboardingResult = await hasSeenOnboarding();
        emit(
          SubscriptionLoaded(
            subscription: subscription,
            hasSeenOnboarding: hasSeenOnboardingResult,
            availableSubscriptions: subscriptions,
          ),
        );
      }
    } catch (e) {
      emit(SubscriptionError(e.toString()));
    }
  }

  Future<void> _onDeleteSubscription(
    DeleteSubscriptionEvent event,
    Emitter<SubscriptionState> emit,
  ) async {
    try {
      await deleteSubscription();
      final subscription = await getSubscriptionStatus();
      final hasSeenOnboardingResult = await hasSeenOnboarding();
      emit(
        SubscriptionLoaded(
          subscription: subscription,
          hasSeenOnboarding: hasSeenOnboardingResult,
        ),
      );
    } catch (e) {
      emit(SubscriptionError(e.toString()));
    }
  }

  Future<void> _onResetOnboardingSeen(
    ResetOnboardingSeenEvent event,
    Emitter<SubscriptionState> emit,
  ) async {
    try {
      await resetOnboardingSeen();
      final subscription = await getSubscriptionStatus();
      final hasSeenOnboardingResult = await hasSeenOnboarding();
      emit(
        SubscriptionLoaded(
          subscription: subscription,
          hasSeenOnboarding: hasSeenOnboardingResult,
        ),
      );
    } catch (e) {
      emit(SubscriptionError(e.toString()));
    }
  }
}
