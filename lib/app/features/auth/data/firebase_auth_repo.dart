// // ignore_for_file: avoid_print

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:dos_insect_app/app/core/utils/user_role.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:flutter/material.dart';
// import '../domain/entities/app_user.dart';
// import '../domain/repos/auth_repo.dart';

// class FirebaseAuthRepo implements AuthRepo {
//   final FirebaseAuth firebaseAuth = FirebaseAuth.instance;

//   @override
//   Future<AppUser?> loginWithEmailPassword(String email, String password) async {
//     try {
//       UserCredential userCredential = await firebaseAuth
//           .signInWithEmailAndPassword(email: email, password: password);

//       final uid = userCredential.user!.uid;

//       // Check if this account is queued for deletion
//       await _handlePendingDeletion(userCredential.user!);

//       final doc = await FirebaseFirestore.instance
//           .collection("users")
//           .doc(uid)
//           .get();

//       if (!doc.exists) return null;
//       return AppUser.fromJson(doc.data()!);
//     } catch (e) {
//       throw Exception('Login failed: $e');
//     }
//   }

//   @override
//   Future<AppUser?> registerWithEmailPassword(
//     String name,
//     String email,
//     String password,
//   ) async {
//     try {
//       UserCredential userCredential = await firebaseAuth
//           .createUserWithEmailAndPassword(email: email, password: password);

//       final user = AppUser(
//         uid: userCredential.user!.uid,
//         email: email,
//         name: name,
//         role: UserRole.user,
//         profilePhoto: '',
//       );

//       await FirebaseFirestore.instance
//           .collection("users")
//           .doc(user.uid)
//           .set(user.toJson());

//       return user;
//     } catch (e) {
//       throw Exception('Registration failed: $e');
//     }
//   }

//   @override
//   Future<void> deleteAccount() async {
//     try {
//       final user = firebaseAuth.currentUser;
//       if (user == null) throw Exception('No user logged in..');

//       await FirebaseFirestore.instance
//           .collection("users")
//           .doc(user.uid)
//           .delete();
//       await user.delete();
//       await logout();
//     } catch (e) {
//       throw Exception('Failed to delete account: $e');
//     }
//   }

//   @override
//   Future<AppUser?> getCurrentUser() async {
//     final firebaseUser = firebaseAuth.currentUser;
//     if (firebaseUser == null) return null;

//     final doc = await FirebaseFirestore.instance
//         .collection("users")
//         .doc(firebaseUser.uid)
//         .get();

//     if (!doc.exists) return null;

//     return AppUser.fromJson(doc.data()!);
//   }

//   @override
//   Future<void> logout() async {
//     await firebaseAuth.signOut();
//   }

//   @override
//   Future<AppUser?> signInWithGoogle() async {
//     try {
//       final GoogleSignInAccount? gUser = await GoogleSignIn().signIn();
//       if (gUser == null) return null;
//       final gAuth = await gUser.authentication;
//       final credential = GoogleAuthProvider.credential(
//         accessToken: gAuth.accessToken,
//         idToken: gAuth.idToken,
//       );

//       UserCredential userCredential = await firebaseAuth.signInWithCredential(
//         credential,
//       );
//       final firebaseUser = userCredential.user;
//       if (firebaseUser == null) return null;

//       // Check if this account is queued for deletion
//       await _handlePendingDeletion(firebaseUser);

//       final docRef = FirebaseFirestore.instance
//           .collection("users")
//           .doc(firebaseUser.uid);
//       final doc = await docRef.get();

//       if (!doc.exists) {
//         final newUser = AppUser(
//           uid: firebaseUser.uid,
//           email: firebaseUser.email ?? '',
//           name: firebaseUser.displayName ?? '',
//           role: UserRole.user,
//           profilePhoto: firebaseUser.photoURL,
//         );
//         await docRef.set(newUser.toJson());
//         return newUser;
//       }
//       return AppUser.fromJson(doc.data()!);
//     } catch (e) {
//       return null;
//     }
//   }

//   @override
//   Future<String> sendPasswordResetEmail(String email) async {
//     try {
//       await firebaseAuth.sendPasswordResetEmail(email: email);
//       return "Password reset link sent sent! Please check your inbox.";
//     } on FirebaseAuthException catch (e) {
//       debugPrint(e.toString());
//       return e.toString();
//     }
//   }

//   /// Checks if the user has been queued for deletion by an admin.
//   /// If so, deletes their Auth account and throws to block login.
//   Future<void> _handlePendingDeletion(User user) async {
//     final pendingRef = FirebaseFirestore.instance
//         .collection("pending_deletions")
//         .doc(user.uid);

//     final pendingDoc = await pendingRef.get();

//     if (pendingDoc.exists) {
//       // Clean up the pending deletion record
//       await pendingRef.delete();

//       // Now delete the Auth account (user is currently signed in = allowed)
//       await user.delete();

//       // Sign out fully
//       await firebaseAuth.signOut();

//       // Block the login flow
//       throw Exception('This account has been deleted by an administrator.');
//     }
//   }
// }
// ignore_for_file: avoid_print
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dos_insect_app/app/core/utils/user_role.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';
import '../domain/entities/app_user.dart';
import '../domain/repos/auth_repo.dart';

class FirebaseAuthRepo implements AuthRepo {
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;

  // ─── Pending Deletion Check ───────────────────────────────────────────────

  /// Called after every sign-in AND on app start (getCurrentUser).
  /// If the admin has queued this UID for deletion, we delete the Auth
  /// account right now (the user is signed in so it's allowed) and throw.
  Future<void> _handlePendingDeletion(User user) async {
    final pendingRef = FirebaseFirestore.instance
        .collection("pending_deletions")
        .doc(user.uid);

    final pendingDoc = await pendingRef.get();

    if (pendingDoc.exists) {
      // Clean up the queue record first
      await pendingRef.delete();
      // Delete the Auth account (allowed because the user is currently signed in)
      await user.delete();
      // Sign out any lingering session
      await firebaseAuth.signOut();

      throw Exception('Your account has been deleted by an administrator.');
    }
  }

  // ─── Auth Methods ─────────────────────────────────────────────────────────

  @override
  Future<AppUser?> getCurrentUser() async {
    final firebaseUser = firebaseAuth.currentUser;
    if (firebaseUser == null) return null;

    // Check pending deletion on every app start
    await _handlePendingDeletion(firebaseUser);

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(firebaseUser.uid)
        .get();

    if (!doc.exists) return null;
    return AppUser.fromJson(doc.data()!);
  }

  @override
  Future<AppUser?> loginWithEmailPassword(String email, String password) async {
    try {
      UserCredential userCredential = await firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);

      // Check pending deletion before allowing login
      await _handlePendingDeletion(userCredential.user!);

      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(userCredential.user!.uid)
          .get();

      if (!doc.exists) return null;
      return AppUser.fromJson(doc.data()!);
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  @override
  Future<AppUser?> registerWithEmailPassword(
    String name,
    String email,
    String password,
  ) async {
    try {
      UserCredential userCredential = await firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);

      final now = DateTime.now();

      final user = AppUser(
        uid: userCredential.user!.uid,
        email: email,
        name: name,
        role: UserRole.user,
        profilePhoto: '',
        createdAt: now
      );

      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .set(user.toJson());

      return user;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw Exception('Unexpected registration error: $e');
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) throw Exception('No user logged in.');

      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .delete();

      await user.delete();
      await logout();
    } catch (e) {
      throw Exception('Failed to delete account: $e');
    }
  }

  @override
  Future<AppUser?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? gUser = await GoogleSignIn().signIn();
      if (gUser == null) return null;

      final gAuth = await gUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: gAuth.accessToken,
        idToken: gAuth.idToken,
      );

      UserCredential userCredential = await firebaseAuth.signInWithCredential(
        credential,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) return null;

      // Check pending deletion before allowing Google sign-in
      await _handlePendingDeletion(firebaseUser);

      final docRef = FirebaseFirestore.instance
          .collection("users")
          .doc(firebaseUser.uid);
      final doc = await docRef.get();

      if (!doc.exists) {
        final now = DateTime.now();

        final newUser = AppUser(
          uid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: firebaseUser.displayName ?? '',
          role: UserRole.user,
          profilePhoto: firebaseUser.photoURL,
          createdAt: now
        );
        await docRef.set(newUser.toJson());
        return newUser;
      }

      return AppUser.fromJson(doc.data()!);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    await firebaseAuth.signOut();
  }

  @override
  Future<String> sendPasswordResetEmail(String email) async {
    try {
      await firebaseAuth.sendPasswordResetEmail(email: email);
      return "Password reset link sent! Please check your inbox.";
    } on FirebaseAuthException catch (e) {
      debugPrint(e.toString());
      return e.toString();
    }
  }
}
