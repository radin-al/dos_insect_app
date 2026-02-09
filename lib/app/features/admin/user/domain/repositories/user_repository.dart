import 'package:ripeness_detection_app/app/core/utils/user_role.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user.dart';

abstract class AdminUserRepository {
  Stream<List<AppUser>> getUsers(UserRole role);
  Future<void> deleteUserAccount(String uid);
}
