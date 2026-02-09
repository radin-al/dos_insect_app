
import 'package:ripeness_detection_app/app/core/utils/user_role.dart';
import 'package:ripeness_detection_app/app/features/admin/user/data/datasource/user_remote_data_source.dart';
import 'package:ripeness_detection_app/app/features/admin/user/domain/repositories/user_repository.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user.dart';

class UserRepositoryImpl implements AdminUserRepository {
  final UserRemoteDataSourceImpl remoteDataSource;

  UserRepositoryImpl(this.remoteDataSource);

  @override
  Stream<List<AppUser>> getUsers(UserRole role) {
    return remoteDataSource.getUsers(role);
  }

  @override
  Future<void> deleteUserAccount(String uid) async {
    return await remoteDataSource.deleteUserAccount(uid);
  }
}
