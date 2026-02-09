part of 'detectable_bloc.dart';

abstract class AdminDetectableState {}

sealed class AdminBookActionState extends AdminDetectableState {}

final class AdminBookInitial extends AdminDetectableState {}

class AdminBookLoading extends AdminDetectableState {}

class AdminBookLoaded extends AdminDetectableState {
  final List<Detectable> detectables;
  AdminBookLoaded({required this.detectables});
}

class AdminBookError extends AdminDetectableState {
  final String message;
  AdminBookError(this.message);
}

class AdminErrorActionState extends AdminBookActionState {
  final String message;
  AdminErrorActionState(this.message);
}

class NavigateToAdminViewBookPageState extends AdminBookActionState {
  final Detectable detectable;
  NavigateToAdminViewBookPageState({required this.detectable});
}

class AdminUploadingPostState extends AdminBookActionState {}

class NavigateToCreateBookPageState extends AdminBookActionState {}

class NavigateToEditBookPageState extends AdminBookActionState {
  final Detectable detectable;
  NavigateToEditBookPageState({required this.detectable});
}

class BookCreatedState extends AdminBookActionState {}

class BookUpdatedState extends AdminBookActionState {}

class BookDeletedState extends AdminBookActionState {}

class BookErrorActionState extends AdminBookActionState {
  final String message;
  BookErrorActionState(this.message);
}
