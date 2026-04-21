import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dos_insect_app/app/core/utils/user_role.dart';
import 'package:dos_insect_app/app/features/admin/user/domain/repositories/user_repository.dart';
import 'package:dos_insect_app/app/features/auth/domain/entities/app_user.dart';
import 'package:dos_insect_app/app/features/auth/domain/entities/app_user_role.dart';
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
          (snapshot) =>
              snapshot.docs.map((doc) => AppUser.fromJson(doc.data())).toList(),
        );
  }

  @override
  Future<void> updateUserName(AppUser? user) async {
    try {
      await firestore.collection('users').doc(user!.uid).update({
        'name': user.name,
        'email': user.email,
      });
    } catch (e) {
      throw Exception("Failed to update user name: $e");
    }
  }

  @override
  Future<void> deleteUserAccount(String uid) async {
    try {
      if (uid.isEmpty) throw Exception('UID can\'t be null or empty.');

      final batch = FirebaseFirestore.instance.batch();

      // Delete user's Firestore document
      final userRef = FirebaseFirestore.instance.collection("users").doc(uid);
      batch.delete(userRef);

      // Queue Auth deletion for when that user next signs in
      final pendingRef = FirebaseFirestore.instance
          .collection("pending_deletions")
          .doc(uid);
      batch.set(pendingRef, {
        'uid': uid,
        'deletedAt': FieldValue.serverTimestamp(),
        'deletedBy': FirebaseAuth.instance.currentUser?.uid,
      });

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to delete user account: $e');
    }
  }
}
