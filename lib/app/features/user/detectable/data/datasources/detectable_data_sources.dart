import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/data/models/user_detectable_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class UserDetectableRemoteDataSource {
  Stream<List<UserDetectableModel>> getDetectablesData();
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
  Stream<List<UserDetectableModel>> getDetectablesData() {
    return firestore
        .collection('detectables')
        // .where('categoryName', isEqualTo: categoryName)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => UserDetectableModel.fromJson(doc.data()))
              .toList(),
        );
  }
}
