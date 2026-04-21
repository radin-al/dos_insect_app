part of 'detectable_bloc.dart';
abstract class UserDetectableEvent {}

class UserLoadDetectableEvent extends UserDetectableEvent {}

class LoadYearLevelsEvent extends UserDetectableEvent {}

class NavigateToViewDetectableEvent extends UserDetectableEvent {
  final Detectable detectable;
  NavigateToViewDetectableEvent({required this.detectable});
}
