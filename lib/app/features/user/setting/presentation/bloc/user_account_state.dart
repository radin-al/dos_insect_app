part of 'user_account_bloc.dart';

@immutable
sealed class UserAccountState {}

sealed class AccountActionState extends UserAccountState {}

final class AccountInitialState extends UserAccountState {}

final class AccountLoadingState extends UserAccountState {}

final class AccountLoadedState extends UserAccountState {
  final AppUser user;
  AccountLoadedState({required this.user});
}

final class AccountErrorState extends UserAccountState {
  final String message;
  AccountErrorState({required this.message});
}

final class AccountErrorActionState extends AccountActionState {
  final String message;
  AccountErrorActionState({required this.message});
}

final class UserUpdatingState extends AccountActionState {}

final class UserVerifyingPasswordState extends AccountActionState {}

final class UserUpdatedState extends AccountActionState {}

final class NavigateToUserProfilePageState extends AccountActionState {
  final AppUser user;
  NavigateToUserProfilePageState({required this.user});
}

final class NavigateToChangePasswordPageState extends AccountActionState {
  final AppUser user;
  NavigateToChangePasswordPageState({required this.user});
}

final class NavigateToThemeSettingPageState extends AccountActionState {}

final class NavigateToVerifyUserPageState extends AccountActionState {}

final class PasswordVerifiedState extends AccountActionState {}

final class LogoutUserAccountState extends AccountActionState {}
