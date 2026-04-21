import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dos_insect_app/app/features/admin/detectable/data/models/admin_detectable_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

abstract class AdminDetectableRemoteDataSource {
  Stream<List<DetectableModel>> getDetectablesData();
  Future<void> createDetectable(
    DetectableModel detectable,
    List<XFile> images,
    int thumbnailIndex,
  );
  Future<void> updateDetectable(
    DetectableModel detectable,
    List<XFile> additionalImages,
    List<String> imagesToRemove,
    dynamic selectedThumbnail,
  );
  Future<void> deleteDetectable(String bookUID);
}

class AdminDetectableRemoteDataSourceImpl
    implements AdminDetectableRemoteDataSource {
  final FirebaseFirestore firestore;
  final SupabaseClient supabase;
  static const String imagesBucket = 'detectable_images';

  AdminDetectableRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    SupabaseClient? supabase,
  }) : firestore = firestore ?? FirebaseFirestore.instance,
       supabase = supabase ?? Supabase.instance.client;

  @override
  Stream<List<DetectableModel>> getDetectablesData() {
    return firestore
        .collection('detectables')
        // .where('categoryName', isEqualTo: categoryName)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DetectableModel.fromJson(doc.data()))
              .toList(),
        );
  }

  @override
  Future<void> createDetectable(
    DetectableModel detectable,
    List<XFile> images,
    int thumbnailIndex,
  ) async {
    if (images.isEmpty) {
      throw Exception("No images selected for upload.");
    }
    if (thumbnailIndex < 0 || thumbnailIndex >= images.length) {
      throw Exception("Invalid thumbnail selection.");
    }
    try {
      final docRef = firestore
          .collection('detectables')
          .doc(detectable.uid ?? firestore.collection('detectables').doc().id);

      final List<String> imageUrls = [];
      for (var image in images) {
        final file = File(image.path);
        final uniqueName = generateUniqueFileName(image);
        final path = '${docRef.id}/$uniqueName';
        await supabase.storage.from(imagesBucket).upload(path, file);
        final publicUrl = supabase.storage
            .from(imagesBucket)
            .getPublicUrl(path);
        imageUrls.add(publicUrl);
      }

      final thumbnailUrl = imageUrls[thumbnailIndex];
      final detectableWithId = detectable.copyWith(
        uid: docRef.id,
        imageUrls: imageUrls,
        thumbnailUrl: thumbnailUrl,
      );
      await docRef.set(detectableWithId.toJson());
    } catch (e) {
      throw Exception("Failed to create detectable: $e");
    }
  }

  String generateUniqueFileName(XFile file) {
    final uuid = const Uuid().v4();
    final extension = file.path.split('.').last;
    return "${DateTime.now().millisecondsSinceEpoch}_$uuid.$extension";
  }

  @override
  Future<void> deleteDetectable(String detectableUid) async {
    try {
      final doc = await firestore
          .collection('detectables')
          .doc(detectableUid)
          .get();
      if (doc.exists) {
        final data = doc.data()!;
        final imageUrls = List<String>.from(data['imageUrls'] ?? []);
        final paths = imageUrls.map((url) {
          final name = url.split('/').last;
          return '$detectableUid/$name';
        }).toList();
        if (paths.isNotEmpty) {
          await supabase.storage.from(imagesBucket).remove(paths);
        }
      }
      await firestore.collection('detectables').doc(detectableUid).delete();
    } catch (e) {
      throw Exception("Failed to delete detectable: $e");
    }
  }

  @override
  Future<void> updateDetectable(
    DetectableModel detectable,
    List<XFile> additionalImages,
    List<String> imagesToRemove,
    dynamic selectedThumbnail,
  ) async {
    try {
      final docRef = firestore.collection('detectables').doc(detectable.uid);
      var currentImageUrls = List<String>.from(detectable.imageUrls);

      // Remove images from storage and list
      for (var url in imagesToRemove) {
        final name = url.split('/').last;
        final path = '${detectable.uid}/$name';
        await supabase.storage.from(imagesBucket).remove([path]);
      }
      currentImageUrls.removeWhere((url) => imagesToRemove.contains(url));

      // Upload additional images
      final List<String> newUrls = [];
      for (var image in additionalImages) {
        final file = File(image.path);
        final uniqueName = generateUniqueFileName(image);
        final path = '${detectable.uid}/$uniqueName';
        await supabase.storage.from(imagesBucket).upload(path, file);
        final publicUrl = supabase.storage
            .from(imagesBucket)
            .getPublicUrl(path);
        newUrls.add(publicUrl);
      }
      currentImageUrls.addAll(newUrls);

      // Determine thumbnail URL
      String thumbnailUrl;
      if (selectedThumbnail is String) {
        if (!currentImageUrls.contains(selectedThumbnail)) {
          throw Exception("Invalid thumbnail selection.");
        }
        thumbnailUrl = selectedThumbnail;
      } else if (selectedThumbnail is int) {
        final idx = selectedThumbnail;
        if (idx < 0 || idx >= newUrls.length) {
          throw Exception("Invalid thumbnail selection.");
        }
        thumbnailUrl = newUrls[idx];
      } else {
        throw Exception("Invalid thumbnail type.");
      }

      final updatedData = {
        'name': detectable.name,
        'specificLocation': detectable.specificLocation,
        'behavior': detectable.behavior,
        'localName': detectable.localName,
        'habitat': detectable.habitat,
        'slug': detectable.slug,
        'isActiveForDetection': detectable.isActiveForDetection,
        'appearance': detectable.appearance,
        'scientificName': detectable.scientificName,
        'description': detectable.description,
        'imageUrls': currentImageUrls,
        'thumbnailUrl': thumbnailUrl,
      };
      await docRef.update(updatedData);
    } catch (e) {
      throw Exception("Failed to update detectable: $e");
    }
  }
}
