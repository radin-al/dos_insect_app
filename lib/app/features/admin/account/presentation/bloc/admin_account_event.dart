part of 'admin_account_bloc.dart';

@immutable
sealed class AdminAccountEvent {}

final class AccountInitial extends AdminAccountEvent {}

final class NavigateToUserProfileEvent extends AdminAccountEvent {
  final AppUser user;
  NavigateToUserProfileEvent({required this.user});
}

final class NavigateToEditUserProfileEvent extends AdminAccountEvent {}

final class NavigateToSettingsEvent extends AdminAccountEvent {}

final class NavigateToChangePasswordEvent extends AdminAccountEvent {}

final class NavigateToThemeSettingEvent extends AdminAccountEvent {}

final class NavigateToVerifyUserPageEvent extends AdminAccountEvent {}

final class VerifyAdminPasswordEvent extends AdminAccountEvent {
  final AppUser user;
  final String password;

  VerifyAdminPasswordEvent({required this.user, required this.password});
}

final class ChangeUserPasswordEvent extends AdminAccountEvent {
  final String newPassword;

  ChangeUserPasswordEvent({required this.newPassword});
}

final class UpdateUserCredentialsEvent extends AdminAccountEvent {
  final AppUser user;
  UpdateUserCredentialsEvent({required this.user});
}

final class UpdateUserProfilePhotoEvent extends AdminAccountEvent {
  final AppUser user;
  final XFile? image;
  UpdateUserProfilePhotoEvent({required this.user, required this.image});
}

final class DeleteUserAdminAccountEvent extends AdminAccountEvent {}

final class LogoutAdminAccountEvent extends AdminAccountEvent {}
