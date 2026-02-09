import 'package:ripeness_detection_app/app/features/user/detectable/domain/entities/detectable.dart';

abstract class UserDetectableRepository {
  Stream<List<UserDetectable>> getDetectablesData();
}
