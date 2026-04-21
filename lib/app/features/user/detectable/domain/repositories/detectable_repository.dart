import 'package:dos_insect_app/app/features/admin/detectable/domain/entities/detectable.dart';

abstract class UserDetectableRepository {
  Stream<List<Detectable>> getDetectablesData();
}
