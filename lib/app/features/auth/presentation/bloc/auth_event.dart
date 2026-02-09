part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent {}

final class AuthInitialEvent extends AuthEvent {}

final class LoginEvent extends AuthEvent {
  final String email;
  final String password;
  LoginEvent({required this.email, required this.password});
}

final class RegisterEvent extends AuthEvent {
  final String name;
  final String email;
  final String password;
  RegisterEvent(
      {required this.name, required this.email, required this.password});
}

final class SignInWithGoogleEvent extends AuthEvent {}

final class NavigateRegisterPageClickEvent extends AuthEvent {}

final class NavigateLoginPageClickEvent extends AuthEvent {}

final class ForgotPasswordClickEvent extends AuthEvent {
  final String email;
  ForgotPasswordClickEvent({required this.email});
}

final class DeleteAccountEvent extends AuthEvent {}

final class LogoutEvent extends AuthEvent {}

final class NavigateToAccountRecoveryPageClickEvent extends AuthEvent {}
