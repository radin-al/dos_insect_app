import 'package:ripeness_detection_app/app/features/user/detectable/data/datasources/detectable_data_sources.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/domain/entities/detectable.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/domain/repositories/detectable_repository.dart';

class UserDetectableRepositoryImpl implements UserDetectableRepository {
  final UserDetectableRemoteDataSource remoteDataSource;
  UserDetectableRepositoryImpl(this.remoteDataSource);

  @override
  Stream<List<UserDetectable>> getDetectablesData() {
    return remoteDataSource.getDetectablesData();
  }
}
