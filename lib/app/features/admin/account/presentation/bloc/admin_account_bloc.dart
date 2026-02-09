import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:ripeness_detection_app/app/features/admin/account/data/account_repository_impl.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/repos/auth_repo.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meta/meta.dart';

part 'admin_account_event.dart';
part 'admin_account_state.dart';

class AdminAccountBloc extends Bloc<AdminAccountEvent, AdminAccountState> {
  final accountRepo = AdminAccountRepositoryImpl();
  final AuthRepo authRepo;
  AppUser? _currentUser;

  AdminAccountBloc({required this.authRepo}) : super(AccountInitialState()) {
    on<AccountInitial>(_accountInitialEvent);
    on<NavigateToUserProfileEvent>(_navigateToUserProfileEvent);
    on<NavigateToThemeSettingEvent>(_navigateToThemeSettingEvent);
    on<UpdateUserCredentialsEvent>(_updateUserCredentialsEvent);
    on<UpdateUserProfilePhotoEvent>(_updateUserProfilePhotoEvent);
    // on<DeleteAdminAccountEvent>(_deleteAccountEvent);
    on<NavigateToVerifyUserPageEvent>(_navigateToVerifyUserPageEvent);
    on<VerifyAdminPasswordEvent>(_verifyUserPasswordEvent);
    on<NavigateToSettingsEvent>(_navigateToSettingsEvent);
    on<NavigateToChangePasswordEvent>(_navigateToChangePasswordEvent);
    on<ChangeUserPasswordEvent>(_changeUserPasswordEvent);
    on<LogoutAdminAccountEvent>(_logoutEvent);
  }

  AppUser? get currentUser => _currentUser;

  FutureOr<void> _accountInitialEvent(
    AccountInitial event,
    Emitter<AdminAccountState> emit,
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
    Emitter<AdminAccountState> emit,
  ) {
    emit(NavigateToThemeSettingPageState());
  }

  FutureOr<void> _navigateToUserProfileEvent(
    NavigateToUserProfileEvent event,
    Emitter<AdminAccountState> emit,
  ) async {
    emit(NavigateToUserProfilePageState(user: event.user));
    emit(AccountLoadedState(user: event.user));
  }

  FutureOr<void> _logoutEvent(
    LogoutAdminAccountEvent event,
    Emitter<AdminAccountState> emit,
  ) {
    emit(LogoutAdminAccountState());
  }

  FutureOr<void> _updateUserCredentialsEvent(
    UpdateUserCredentialsEvent event,
    Emitter<AdminAccountState> emit,
  ) async {
    emit(AdminUpdatingState());
    try {
      await accountRepo.updateUserName(event.user);
      _currentUser = await authRepo.getCurrentUser();
      emit(AdminUpdatedState());
      emit(AccountLoadedState(user: _currentUser!));
    } catch (e) {
      final String message = e.toString();
      emit(
        AdminAccountErrorActionState(
          message: 'Failed to update user credentials: $message.',
        ),
      );
    }
  }

  FutureOr<void> _navigateToChangePasswordEvent(
    NavigateToChangePasswordEvent event,
    Emitter<AdminAccountState> emit,
  ) async {
    emit(AccountLoadingState());
    try {
      emit(NavigateToChangePasswordPageState(user: _currentUser!));
      emit(AccountLoadedState(user: _currentUser!));
    } catch (e) {
      final String message = e.toString();
      emit(
        AdminAccountErrorActionState(
          message: 'Failed to redirects to change password page: $message.',
        ),
      );
    }
  }

  FutureOr<void> _navigateToSettingsEvent(
    NavigateToSettingsEvent event,
    Emitter<AdminAccountState> emit,
  ) {
    emit(NavigateToSettingsPageState());
  }

  FutureOr<void> _updateUserProfilePhotoEvent(
    UpdateUserProfilePhotoEvent event,
    Emitter<AdminAccountState> emit,
  ) async {
    try {
      emit(AdminUpdatingState());
      await accountRepo.updateProfilePhoto(event.user, event.image);
      _currentUser = await authRepo.getCurrentUser();
      emit(AdminUpdatedState());
      emit(AccountLoadedState(user: _currentUser!));
    } catch (e) {
      final String message = e.toString();
      emit(
        AdminAccountErrorActionState(
          message: 'Failed to update user profile photo: $message.',
        ),
      );
    }
  }

  FutureOr<void> _navigateToVerifyUserPageEvent(
    NavigateToVerifyUserPageEvent event,
    Emitter<AdminAccountState> emit,
  ) {
    emit(NavigateToVerifyUserPageState());
  }

  FutureOr<void> _verifyUserPasswordEvent(
    VerifyAdminPasswordEvent event,
    Emitter<AdminAccountState> emit,
  ) async {
    try {
      final user = await authRepo.getCurrentUser();
      emit(AdminVerifyingPasswordState());
      final isValid = await accountRepo.verifyUserPassword(user!, event.password);
      if (!isValid) {
        emit(AdminAccountErrorActionState(message: 'Password do not match!'));
        return;
      }
      emit(PasswordVerifiedState());
      emit(AccountLoadedState(user: _currentUser!));
    } catch (e) {
      emit(AdminAccountErrorActionState(message: e.toString()));
    }
  }

  FutureOr<void> _changeUserPasswordEvent(
    ChangeUserPasswordEvent event,
    Emitter<AdminAccountState> emit,
  ) async {
    try {
      emit(AdminUpdatingState());
      await accountRepo.adminChangePassword(event.newPassword);
      emit(AdminPasswordUpdatedState());
    } catch (e) {
      final String message = e.toString();
      emit(
        AdminAccountErrorActionState(message: 'Failed to change password: $message.'),
      );
    }
  }
}
