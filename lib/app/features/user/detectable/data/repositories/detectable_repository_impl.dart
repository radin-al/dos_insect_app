import 'package:dos_insect_app/app/features/admin/detectable/domain/entities/detectable.dart';
import 'package:dos_insect_app/app/features/user/detectable/data/datasources/detectable_data_sources.dart';
import 'package:dos_insect_app/app/features/user/detectable/domain/repositories/detectable_repository.dart';

class UserDetectableRepositoryImpl implements UserDetectableRepository {
  final UserDetectableRemoteDataSource remoteDataSource;
  UserDetectableRepositoryImpl(this.remoteDataSource);

  @override
  Stream<List<Detectable>> getDetectablesData() {
    return remoteDataSource.getDetectablesData();
  }
}
