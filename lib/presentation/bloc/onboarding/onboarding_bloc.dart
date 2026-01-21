import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/set_onboarding_seen.dart';
import 'onboarding_event.dart';
import 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  final SetOnboardingSeen setOnboardingSeen;

  OnboardingBloc({required this.setOnboardingSeen})
    : super(const OnboardingInitial()) {
    on<OnboardingStarted>(_onOnboardingStarted);
    on<OnboardingCompleted>(_onOnboardingCompleted);
  }

  Future<void> _onOnboardingStarted(
    OnboardingStarted event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(const OnboardingInProgress(0));
  }

  Future<void> _onOnboardingCompleted(
    OnboardingCompleted event,
    Emitter<OnboardingState> emit,
  ) async {
    await setOnboardingSeen();
    emit(const OnboardingCompletedState());
  }
}
