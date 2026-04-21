// ignore_for_file: unused_local_variable, avoid_print

import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dos_insect_app/app/features/auth/domain/entities/app_user.dart';
import 'package:dos_insect_app/app/features/auth/domain/repos/auth_repo.dart';
import 'package:meta/meta.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepo authRepo;
  AppUser? _currentUser;

  AuthBloc({required this.authRepo}) : super(AuthInitial()) {
    // on<AuthEvent>(authInitial);
    on<AuthInitialEvent>(authInitial);
    on<LoginEvent>(loginButtonClickEvent);
    on<RegisterEvent>(registerEvent);
    on<SignInWithGoogleEvent>(signInWithGoogleEvent);
    on<ForgotPasswordClickEvent>(forgotPasswordClickEvent);
    on<DeleteAccountEvent>(deleteAccountEvent);
    on<LogoutEvent>(logoutEvent);
    on<NavigateToAccountRecoveryPageClickEvent>(
      _navigateToAccountRecoveryPageClickEvent,
    );

    // Navigation Bloc
    on<NavigateRegisterPageClickEvent>(navigateRegisterPageClickEvent);
    on<NavigateLoginPageClickEvent>(navigateLoginPageClickEvent);
  }

  AppUser? get currentUser => _currentUser;

  // FutureOr<void> authInitial(AuthEvent event, Emitter<AuthState> emit) async {
  //   emit(AuthLoadingState());

  //   final AppUser? user = await authRepo.getCurrentUser();

  //   if (user != null) {
  //     _currentUser = user;
  //     emit(AuthenticatedState(user: user));
  //   } else {
  //     emit(UnauthenticatedState());
  //   }
  // }
  FutureOr<void> authInitial(AuthEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoadingState());

    try {
      final AppUser? user = await authRepo.getCurrentUser();

      if (user != null) {
        _currentUser = user;
        emit(AuthenticatedState(user: user));
      } else {
        emit(UnauthenticatedState());
      }
    } catch (e) {
      // Covers the case where the account was deleted by admin while user was
      // logged in — the pending deletion check in getCurrentUser will throw.
      emit(AuthErrorState(message: e.toString()));
      emit(UnauthenticatedState());
    }
  }

  FutureOr<void> loginButtonClickEvent(
    LoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(AuthLoadingState());
      final user = await authRepo.loginWithEmailPassword(
        event.email,
        event.password,
      );

      if (user != null) {
        _currentUser = user;
        emit(AuthenticatedState(user: user));
      } else {
        emit(UnauthenticatedState());
      }
    } catch (e) {
      final String message = e.toString();
      emit(AuthErrorState(message: 'Incorrect email or password'));
      emit(UnauthenticatedState());
    }
  }

  FutureOr<void> registerEvent(
    RegisterEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(AuthLoadingState());
      final user = await authRepo.registerWithEmailPassword(
        event.name,
        event.email,
        event.password,
      );

      await authRepo.logout();

      emit(AccountCreatedState());
      emit(UnauthenticatedState());
    } on FirebaseAuthException catch (e) {
      // Optional: you can handle again here if you prefer bloc-level messages
      emit(AuthErrorState(message: _mapFirebaseAuthError(e)));
      emit(UnauthenticatedState());
    } catch (e) {
      print(e.toString());
      emit(
        AuthErrorState(message: e.toString().replaceFirst('Exception: ', '')),
      );
      emit(UnauthenticatedState());
    }
  }

  String _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already taken.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'invalid-email':
        return 'Invalid email format.';
      case 'operation-not-allowed':
        return 'Sign-up is currently disabled.';
      default:
        return e.message ?? 'Registration failed (${e.code})';
    }
  }

  FutureOr<void> signInWithGoogleEvent(
    SignInWithGoogleEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(AuthSignInWithGoogleLoadingState());
      final user = await authRepo.signInWithGoogle();

      if (user != null) {
        _currentUser = user;
        emit(AuthenticatedState(user: user));
      } else {
        emit(UnauthenticatedState());
      }
    } catch (e) {
      emit(AuthErrorState(message: e.toString()));
      emit(UnauthenticatedState());
    }
  }

  FutureOr<void> logoutEvent(LogoutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoadingState());
    await authRepo.logout();
    emit(UnauthenticatedState());
  }

  FutureOr<void> deleteAccountEvent(
    DeleteAccountEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(AuthLoadingState());
      await authRepo.deleteAccount();
      emit(UnauthenticatedState());
    } catch (e) {
      emit(AuthErrorState(message: e.toString()));
      emit(UnauthenticatedState());
    }
  }

  FutureOr<void> navigateRegisterPageClickEvent(
    NavigateRegisterPageClickEvent event,
    Emitter<AuthState> emit,
  ) {
    emit(NavigateRegisterPageClickedState());
  }

  FutureOr<void> navigateLoginPageClickEvent(
    NavigateLoginPageClickEvent event,
    Emitter<AuthState> emit,
  ) {
    emit(NavigateLoginPageClickedState());
  }

  // FutureOr<void> forgotPasswordClickEvent(ForgotPasswordClickEvent event, Emitter<AuthState> emit) async {
  //   try {
  //     emit(AuthLoadingState());
  //     await authRepo.sendPasswordResetEmail(event.email);
  //     emit(UnauthenticatedState());
  //   } catch (e) {
  //     emit(AuthErrorState(message: e.toString()));
  //     emit(UnauthenticatedState());
  //   }
  // }

  FutureOr<void> _navigateToAccountRecoveryPageClickEvent(
    NavigateToAccountRecoveryPageClickEvent event,
    Emitter<AuthState> emit,
  ) {
    emit(NavigateToAccountRecoveryPageClickState());
  }

  FutureOr<void> forgotPasswordClickEvent(
    ForgotPasswordClickEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(VerifyingEmailActionState());
      final message = await authRepo.sendPasswordResetEmail(event.email);
      emit(PasswordResetLinkSentState(message: message));
    } catch (e) {
      emit(AuthErrorState(message: e.toString()));
      emit(UnauthenticatedState());
    }
  }
}
