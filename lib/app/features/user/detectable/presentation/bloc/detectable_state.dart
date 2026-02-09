part of 'detectable_bloc.dart';

abstract class UserDetectableState {}

sealed class UserDetectableActionState extends UserDetectableState {}

final class UserDetectableInitialState extends UserDetectableState {}

class UserDetectableLoadingState extends UserDetectableState {}

class UserDetectableLoadedState extends UserDetectableState {
  final List<UserDetectable> detectables;
  UserDetectableLoadedState({required this.detectables});
}

class UserDetectableErrorState extends UserDetectableState {
  final String message;
 UserDetectableErrorState(this.message);
}

class UserErrorActionState extends UserDetectableActionState {
  final String message;
  UserErrorActionState(this.message);
}

class NavigateToViewDetectableState extends UserDetectableActionState {
  final UserDetectable detectable;
  NavigateToViewDetectableState({required this.detectable});
}
