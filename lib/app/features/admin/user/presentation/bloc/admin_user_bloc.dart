import 'package:bloc/bloc.dart';
import 'package:dos_insect_app/app/core/utils/user_role.dart';
import 'package:dos_insect_app/app/features/admin/user/domain/repositories/user_repository.dart';
import 'package:dos_insect_app/app/features/auth/domain/entities/app_user.dart';
import 'package:meta/meta.dart';

part 'admin_user_event.dart';
part 'admin_user_state.dart';

class AdminUserBloc extends Bloc<AdminUserEvent, AdminUserState> {
  final AdminUserRepository repository;

  AdminUserBloc(this.repository) : super(AdminUserInitial()) {
    on<AdminUserEvent>((event, emit) {
    });

    on<AdminLoadUsers>((event, emit) async {
      emit(AdminUserLoading());

        await emit.forEach<List<AppUser>>(
        repository.getUsers(UserRole.user),
        onData: (books) =>
            AdminUserLoaded(users: books),
        onError: (e, _) => AdminUserError(message: "Failed to load users ${e.toString()}"),
      );
    });

    on<AdminDeleteUserAccountEvent>((event, emit) async {
    try {
      await repository.deleteUserAccount(event.uid);
      emit(AdminUserAccountDeletedState());
    } catch (e) {
      String error = e.toString();
      emit(AdminUserError(message: error));
    }
  });

    on<AdminUpdateUserCredentialEvent>((event, emit) async {
    emit(AdminUpdatingUserState());
    try {
      await repository.updateUserName(event.user);

      emit(AdminUpdatedUserState());
    } catch (e) {
      final String message = e.toString();
      emit(
        AdminUserError(
          message: 'Failed to update user credentials: $message.',
        ),
      );
    }  });

  on<NavigateToUserProfileEvent>((event, emit) async {
    emit(NavigateToUserProfileState(user: event.user));
  });
  }
}
