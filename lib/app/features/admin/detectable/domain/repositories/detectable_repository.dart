import 'package:image_picker/image_picker.dart';
import 'package:ripeness_detection_app/app/features/admin/detectable/domain/entities/detectable.dart';

abstract class AdminDetectableRepository {
  Stream<List<Detectable>> getDetectablesData();
  Future<void> createDetectable(Detectable detectable, List<XFile> images, int thumbnailIndex);
  Future<void> updateDetectable(Detectable detectable, List<XFile> additionalImages, List<String> imagesToRemove, dynamic selectedThumbnail);
  Future<void> deleteDetectable(String detectableUid);
}
