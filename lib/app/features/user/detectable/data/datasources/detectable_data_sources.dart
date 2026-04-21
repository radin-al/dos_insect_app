import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dos_insect_app/app/features/admin/detectable/data/models/admin_detectable_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class UserDetectableRemoteDataSource {
  Stream<List<DetectableModel>> getDetectablesData();
}

class UserDetectableRemoteDataSourceImpl implements UserDetectableRemoteDataSource {
  final FirebaseFirestore firestore;
  final SupabaseClient supabase;
  static const String imagesBucket = 'detectable_images';

  UserDetectableRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    SupabaseClient? supabase,
  }) : firestore = firestore ?? FirebaseFirestore.instance,
       supabase = supabase ?? Supabase.instance.client;

  @override
  Stream<List<DetectableModel>> getDetectablesData() {
    return firestore
        .collection('detectables')
        .where('isActiveForDetection', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DetectableModel.fromJson(doc.data()))
              .toList(),
        );
  }
}
