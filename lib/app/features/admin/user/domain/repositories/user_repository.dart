import 'package:dos_insect_app/app/core/utils/user_role.dart';
import 'package:dos_insect_app/app/features/auth/domain/entities/app_user.dart';

abstract class AdminUserRepository {
  Stream<List<AppUser>> getUsers(UserRole role);
  Future<void> deleteUserAccount(String uid);
  Future<void> updateUserName(AppUser? user);
}
