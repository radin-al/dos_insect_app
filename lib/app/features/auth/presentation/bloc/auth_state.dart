part of 'auth_bloc.dart';

@immutable
sealed class AuthState {}

final class AuthActionState extends AuthState {}

final class AuthInitial extends AuthState {}

final class AuthLoadingState extends AuthState {}

final class AuthenticatedState extends AuthState {
  final AppUser user;
  AuthenticatedState({required this.user});
}

final class AuthSignInWithGoogleLoadingState extends AuthState {}

final class UnauthenticatedState extends AuthState {}

final class AuthErrorState extends AuthState {
  final String message;
  AuthErrorState({required this.message});
}

final class AccountCreatedState extends AuthActionState {}

final class NavigateRegisterPageClickedState extends AuthActionState {}

final class NavigateLoginPageClickedState extends AuthActionState {}

final class NavigateToAccountRecoveryPageClickState extends AuthActionState {}

final class PasswordResetLinkSentState extends AuthState {
  final String message;
  PasswordResetLinkSentState({required this.message});
}

final class VerifyingEmailActionState extends AuthActionState {}
