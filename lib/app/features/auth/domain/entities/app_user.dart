
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dos_insect_app/app/core/utils/user_role.dart';
import 'package:dos_insect_app/app/features/auth/domain/entities/app_user_role.dart';

class AppUser {
  final String uid;
  final String email;
  final String? name;
  final String? work;
  final UserRole? role;
  final String? profilePhoto;
  final DateTime? createdAt;

  AppUser({
    required this.uid,
    required this.email,
    this.name,
    this.work,
    this.role = UserRole.user,
    this.profilePhoto,
    this.createdAt,
  });

  // convert app user -> json
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'work': work,
      'role': role!.value,
      'profilePhoto': profilePhoto,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
    };
  }

  // convert json -> app user
  factory AppUser.fromJson(Map<String, dynamic> jsonUser) {
    return AppUser(
      uid: jsonUser['uid'],
      email: jsonUser['email'],
      name: jsonUser['name'],
      work: jsonUser['work'],
      role: UserRoleX.fromString(jsonUser['role']),
      profilePhoto: jsonUser['profilePhoto'],
      createdAt: jsonUser['createdAt'] != null
          ? (jsonUser['createdAt'] as Timestamp).toDate()
          : null,
    );
  }
}
