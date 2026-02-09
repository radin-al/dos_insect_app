import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ripeness_detection_app/app/core/utils/user_role.dart';
import 'package:ripeness_detection_app/app/features/admin/user/domain/repositories/user_repository.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user_role.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;

class UserRemoteDataSourceImpl implements AdminUserRepository {
  final FirebaseFirestore firestore;

  UserRemoteDataSourceImpl(this.firestore);

  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;

  @override
  Stream<List<AppUser>> getUsers(UserRole role) {
    return firestore
        .collection('users')
        .where('role', isEqualTo: role.value)
        // .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AppUser.fromJson(doc.data()))
              .toList(),
        );
  }

  @override
  Future<void> deleteUserAccount(String uid) async {
    try {
      if (uid.isEmpty) throw Exception('UID can\'t be null or empty.');

      await FirebaseFirestore.instance.collection("users").doc(uid).delete();
    } catch (e) {
      throw Exception('Failed to delete user account: $e');
    }
  }
}
