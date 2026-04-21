part of 'admin_user_bloc.dart';

@immutable
sealed class AdminUserState {}

sealed class AdminUserActionState extends AdminUserState {}

final class AdminUserInitial extends AdminUserState {}

class AdminUserLoading extends AdminUserState {}

class AdminUserLoaded extends AdminUserState {
  final List<AppUser> users;

  AdminUserLoaded({required this.users});
}

class AdminYearLevelsLoadedState extends AdminUserActionState {}

class AdminUserError extends AdminUserState {
  final String message;
  AdminUserError({required this.message});
}

class AdminUserAccountDeletedState extends AdminUserActionState {}

class NavigateToUserProfileState extends AdminUserActionState {
  final AppUser user;
  NavigateToUserProfileState({required this.user});
}
final class AdminUpdatingUserState extends AdminUserActionState {}

final class AdminUpdatedUserState extends AdminUserActionState {}
