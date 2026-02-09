import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user.dart';
import 'package:image_picker/image_picker.dart';

abstract class AdminAccountRepository {
  Future<void> updateUserName(AppUser? user);
  Future<bool> verifyUserPassword(AppUser? user, String password);
  Future<void> updateProfilePhoto(AppUser? user, XFile? image);
  Future<void> updateUserPassword(AppUser? user, String newPassword);
  Future<void> adminChangePassword(String newPassword);
}
