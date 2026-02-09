part of 'user_account_bloc.dart';

@immutable
sealed class UserAccountEvent {}

final class AccountInitial extends UserAccountEvent {}

final class NavigateToUserProfileEvent extends UserAccountEvent {
  final AppUser user;
  NavigateToUserProfileEvent({required this.user});
}

final class NavigateToEditUserProfileEvent extends UserAccountEvent {}

final class NavigateToChangePasswordEvent extends UserAccountEvent {}

final class NavigateToThemeSettingEvent extends UserAccountEvent {}

final class NavigateToVerifyUserPageEvent extends UserAccountEvent {}

final class VerifyUserPasswordEvent extends UserAccountEvent {
  final AppUser user;
  final String password;

  VerifyUserPasswordEvent({required this.user, required this.password});
}

final class ChangeUserPasswordEvent extends UserAccountEvent {
  final String newPassword;

  ChangeUserPasswordEvent({required this.newPassword});
}

final class UpdateUserCredentialsEvent extends UserAccountEvent {
  final AppUser user;
  UpdateUserCredentialsEvent({required this.user});
}

final class UpdateUserProfilePhotoEvent extends UserAccountEvent {
  final AppUser user;
  final XFile? image;
  UpdateUserProfilePhotoEvent({required this.user, required this.image});
}

final class DeleteUserUserAccountEvent extends UserAccountEvent {}

final class LogoutUserAccountEvent extends UserAccountEvent {}
