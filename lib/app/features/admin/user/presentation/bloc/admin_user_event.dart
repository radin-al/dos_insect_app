part of 'admin_user_bloc.dart';

@immutable
sealed class AdminUserEvent {}

class AdminLoadUsers extends AdminUserEvent {}

class AdminDeleteUserAccountEvent extends AdminUserEvent {
  final String uid;
  AdminDeleteUserAccountEvent({required this.uid});
}

class AdminUpdateUserCredentialEvent extends AdminUserEvent {
  final AppUser user;
  AdminUpdateUserCredentialEvent({required this.user});
}


class NavigateToUserProfileEvent extends AdminUserEvent {
  final AppUser user;
  NavigateToUserProfileEvent({required this.user});
}
