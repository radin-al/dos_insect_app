part of 'admin_account_bloc.dart';

@immutable
sealed class AdminAccountState {}

sealed class AccountActionState extends AdminAccountState {}

final class AccountInitialState extends AdminAccountState {}

final class AccountLoadingState extends AdminAccountState {}

final class AccountLoadedState extends AdminAccountState {
  final AppUser user;
  AccountLoadedState({required this.user});
}

final class AccountErrorState extends AdminAccountState {
  final String message;
  AccountErrorState({required this.message});
}

final class AdminAccountErrorActionState extends AccountActionState {
  final String message;
  AdminAccountErrorActionState({required this.message});
}

final class AdminUpdatingState extends AccountActionState {}

final class AdminVerifyingPasswordState extends AccountActionState {}

final class AdminPasswordUpdatedState extends AccountActionState {}

final class PasswordVerifiedState extends AccountActionState {}

final class AdminUpdatedState extends AccountActionState {}

final class NavigateToUserProfilePageState extends AccountActionState {
  final AppUser user;
  NavigateToUserProfilePageState({required this.user});
}

final class NavigateToChangePasswordPageState extends AccountActionState {
  final AppUser user;
  NavigateToChangePasswordPageState({required this.user});
}

final class NavigateToSettingsPageState extends AccountActionState {}

final class NavigateToThemeSettingPageState extends AccountActionState {}

final class NavigateToVerifyUserPageState extends AccountActionState {}

final class DeleteUserAdminAccountState extends AccountActionState {}

final class LogoutAdminAccountState extends AccountActionState {}
