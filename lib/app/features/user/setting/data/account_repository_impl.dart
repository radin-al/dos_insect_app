// ignore_for_file: avoid_print

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user.dart';
import 'package:ripeness_detection_app/app/features/user/setting/domain/repo/account_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class AccountRepositoryImpl implements AccountRepository {
  final FirebaseFirestore firestore;
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final SupabaseClient supabase;

  AccountRepositoryImpl({
    FirebaseFirestore? firestore,
    SupabaseClient? supabase,
  }) : firestore = firestore ?? FirebaseFirestore.instance,
       supabase = supabase ?? Supabase.instance.client;

  @override
  Future<void> updateUseCredentials(AppUser user) async {
    try {
      await firestore.collection('users').doc(user.uid).update({
        'name'          : user.name,
      });
    } catch (e) {
      throw Exception("Failed to update user name: $e");
    }
  }

  @override
  Future<void> updateProfilePhoto(AppUser user, XFile? image) async {
    try {
      if (image == null) {
        print('Error: No image provided');
        throw Exception('No image selected.');
      }

      // Check if file exists
      final file = File(image.path);
      if (!await file.exists()) {
        print('Error: File does not exist at path: ${image.path}');
        throw Exception('Image file does not exist');
      }

      var uid = const Uuid().v4();
      String uniqueFileName = "${user.uid}_$uid.jpg";

      await supabase.storage
          .from('images')
          .upload(
            uniqueFileName,
            file,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      final publicUrl = supabase.storage
          .from('images')
          .getPublicUrl(uniqueFileName);

      await firestore.collection('users').doc(user.uid).update({
        'profilePhoto': publicUrl,
      });
    } catch (e) {
      print('Error message: $e');
      throw Exception("Failed to update profile photo: $e");
    }
  }

  @override
  Future<bool> verifyUserPassword(AppUser user, String password) async {
    try {
      UserCredential userCredential = await firebaseAuth
          .signInWithEmailAndPassword(email: user.email, password: password);

      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(userCredential.user!.uid)
          .get();

      if (!doc.exists) return false;

      return true;
    } catch (e) {
      print(e.toString());
      throw Exception('Password do not match');
    }
  }

  @override
  Future<void> updateUserPassword(AppUser user, String newPassword) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) throw Exception('No user logged in.');
      await user.updatePassword(newPassword);
    } catch (e) {
      throw Exception('Failed to change password: ${e.toString()}');
    }
  }
}
