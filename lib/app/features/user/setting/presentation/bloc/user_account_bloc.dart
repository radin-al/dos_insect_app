import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/repos/auth_repo.dart';
import 'package:ripeness_detection_app/app/features/user/setting/data/account_repository_impl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meta/meta.dart';

part 'user_account_event.dart';
part 'user_account_state.dart';

class UserAccountBloc extends Bloc<UserAccountEvent, UserAccountState> {
  final accountRepo = AccountRepositoryImpl();
  final AuthRepo authRepo;
  AppUser? _currentUser;

  UserAccountBloc({required this.authRepo}) : super(AccountInitialState()) {
    on<AccountInitial>(_accountInitialEvent);
    on<NavigateToUserProfileEvent>(_navigateToUserProfileEvent);
    on<NavigateToThemeSettingEvent>(_navigateToThemeSettingEvent);
    on<UpdateUserCredentialsEvent>(_updateUserCredentialsEvent);
    on<UpdateUserProfilePhotoEvent>(_updateUserProfilePhotoEvent);
    on<NavigateToVerifyUserPageEvent>(_navigateToVerifyUserPageEvent);
    on<VerifyUserPasswordEvent>(_verifyUserPasswordEvent);
    on<ChangeUserPasswordEvent>(_changeUserPasswordEvent);
    on<NavigateToChangePasswordEvent>(_navigateToChangePasswordEvent);
    on<LogoutUserAccountEvent>(_logoutEvent);
  }

  AppUser? get currentUser => _currentUser;

  FutureOr<void> _accountInitialEvent(
    AccountInitial event,
    Emitter<UserAccountState> emit,
  ) async {
    try {
      emit(AccountLoadingState());

      final AppUser? user = await authRepo.getCurrentUser();

      if (user != null) {
        _currentUser = user;
        emit(AccountLoadedState(user: _currentUser!));
      }
    } catch (e) {
      emit(AccountErrorState(message: e.toString()));
    }
  }

  FutureOr<void> _navigateToThemeSettingEvent(
    NavigateToThemeSettingEvent event,
    Emitter<UserAccountState> emit,
  ) {
    emit(NavigateToThemeSettingPageState());
  }

  FutureOr<void> _navigateToUserProfileEvent(
    NavigateToUserProfileEvent event,
    Emitter<UserAccountState> emit,
  ) async {

    emit(NavigateToUserProfilePageState(
        user: event.user,
      ));
  }

  FutureOr<void> _logoutEvent(
    LogoutUserAccountEvent event,
    Emitter<UserAccountState> emit,
  ) {
    emit(LogoutUserAccountState());
  }

  FutureOr<void> _updateUserCredentialsEvent(
    UpdateUserCredentialsEvent event,
    Emitter<UserAccountState> emit,
  ) async {
    emit(UserUpdatingState());
    try {
      await accountRepo.updateUseCredentials(event.user);
      _currentUser = await authRepo.getCurrentUser();
      emit(UserUpdatedState());
      emit(AccountLoadedState(user: _currentUser!));
    } catch (e) {
      final String message = e.toString();
      emit(
        AccountErrorState(
          message: 'Failed to update user credentials: $message.',
        ),
      );
    }
  }

  FutureOr<void> _navigateToChangePasswordEvent(
    NavigateToChangePasswordEvent event,
    Emitter<UserAccountState> emit,
  ) async {
    emit(AccountLoadingState());
    try {
      emit(NavigateToChangePasswordPageState(user: _currentUser!));
      emit(AccountLoadedState(user: _currentUser!));
    } catch (e) {
      final String message = e.toString();
      emit(
        AccountErrorState(
          message: 'Failed to redirects to change password page: $message.',
        ),
      );
    }
  }

  FutureOr<void> _updateUserProfilePhotoEvent(
    UpdateUserProfilePhotoEvent event,
    Emitter<UserAccountState> emit,
  ) async {
    try {
      emit(UserUpdatingState());

      await accountRepo.updateProfilePhoto(event.user, event.image);

      _currentUser = await authRepo.getCurrentUser();

      emit(UserUpdatedState());
      emit(AccountLoadedState(user: _currentUser!));
    } catch (e) {
      final String message = e.toString();
      emit(
        AccountErrorState(
          message: 'Failed to update user profile photo: $message.',
        ),
      );
    }
  }

  FutureOr<void> _navigateToVerifyUserPageEvent(
    NavigateToVerifyUserPageEvent event,
    Emitter<UserAccountState> emit,
  ) {
    emit(NavigateToVerifyUserPageState());
  }

  FutureOr<void> _verifyUserPasswordEvent(
    VerifyUserPasswordEvent event,
    Emitter<UserAccountState> emit,
  ) async {
    try {
      final user = await authRepo.getCurrentUser();
      emit(UserVerifyingPasswordState());
      final isValid = await accountRepo.verifyUserPassword(
        user!,
        event.password,
      );
      if (!isValid) {
        emit(AccountErrorActionState(message: 'Password do not match!'));
        return;
      }
      emit(PasswordVerifiedState());
      emit(AccountLoadedState(user: _currentUser!));
    } catch (e) {
      emit(AccountErrorActionState(message: e.toString()));
    }
  }

  FutureOr<void> _changeUserPasswordEvent(
    ChangeUserPasswordEvent event,
    Emitter<UserAccountState> emit,
  ) async {
    try {
      emit(UserUpdatingState());
      await accountRepo.updateUserPassword(_currentUser!, event.newPassword);
      emit(UserUpdatedState());
      emit(AccountLoadedState(user: _currentUser!));
    } catch (e) {
      final String message = e.toString();
      emit(
        AccountErrorActionState(
          message: 'Failed to change password: $message.',
        ),
      );
    }
  }
}
