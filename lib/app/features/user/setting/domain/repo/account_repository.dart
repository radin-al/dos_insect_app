import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user.dart';
import 'package:image_picker/image_picker.dart';

abstract class AccountRepository {
  Future<void> updateUseCredentials(AppUser user);
  Future<bool> verifyUserPassword(AppUser user, String password);
  Future<void> updateUserPassword(AppUser user, String newPassword);
  Future<void> updateProfilePhoto(AppUser user, XFile? image);
}
