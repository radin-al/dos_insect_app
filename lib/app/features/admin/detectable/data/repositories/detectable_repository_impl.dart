import 'package:dos_insect_app/app/features/admin/detectable/data/models/admin_detectable_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dos_insect_app/app/features/admin/detectable/data/datasources/detectable_data_sources.dart';
import 'package:dos_insect_app/app/features/admin/detectable/domain/entities/detectable.dart';
import 'package:dos_insect_app/app/features/admin/detectable/domain/repositories/detectable_repository.dart';

class AdminDetectableRepositoryImpl implements AdminDetectableRepository {
  final AdminDetectableRemoteDataSource remoteDataSource;
  AdminDetectableRepositoryImpl(this.remoteDataSource);

  @override
  Stream<List<Detectable>> getDetectablesData() {
    return remoteDataSource.getDetectablesData();
  }

  @override
  Future<void> deleteDetectable(String detectableUid) async {
    return await remoteDataSource.deleteDetectable(detectableUid);
  }

  @override
  Future<void> createDetectable(
    Detectable detectable,
    List<XFile> images,
    int thumbnailIndex,
  ) async {
    final detectableModel = DetectableModel(
      uid: detectable.uid,
      userId: detectable.userId,
      name: detectable.name,
      behavior: detectable.behavior,
      localName: detectable.localName,
      specificLocation: detectable.specificLocation,
      habitat: detectable.habitat,
      appearance: detectable.appearance,
      slug: detectable.slug,
      isActiveForDetection: detectable.isActiveForDetection,
      scientificName: detectable.scientificName,
      createdAt: detectable.createdAt,
      description: detectable.description,
      imageUrls: detectable.imageUrls,
      thumbnailUrl: detectable.thumbnailUrl,
    );
    return await remoteDataSource.createDetectable(
      detectableModel,
      images,
      thumbnailIndex,
    );
  }

  @override
  Future<void> updateDetectable(
    Detectable detectable,
    List<XFile> additionalImages,
    List<String> imagesToRemove,
    dynamic selectedThumbnail,
  ) async {
    final detectableModel = DetectableModel(
      uid: detectable.uid,
      userId: detectable.userId,
      name: detectable.name,
      behavior: detectable.behavior,
      localName: detectable.localName,
      specificLocation: detectable.specificLocation,
      habitat: detectable.habitat,
      appearance: detectable.appearance,
      isActiveForDetection: detectable.isActiveForDetection,
      slug: detectable.slug,
      scientificName: detectable.scientificName,
      createdAt: detectable.createdAt,
      description: detectable.description,
      imageUrls: detectable.imageUrls,
      thumbnailUrl: detectable.thumbnailUrl,
    );
    return await remoteDataSource.updateDetectable(
      detectableModel,
      additionalImages,
      imagesToRemove,
      selectedThumbnail,
    );
  }
}
