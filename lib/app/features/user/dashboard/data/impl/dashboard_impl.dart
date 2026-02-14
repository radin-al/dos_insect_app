// ignore_for_file: avoid_print, avoid_types_as_parameter_names

import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ripeness_detection_app/app/features/user/dashboard/domain/entities/detection_stats.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service class for managing detection data with Supabase Storage
///
/// Uses Firestore for database and Supabase for image storage
class DetectionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final SupabaseClient _supabase = Supabase.instance.client;

  static const String _detectionsCollection = 'detections';
  static const String _supabaseBucket = 'detectable_images';

  /// Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  /// Save detection result to Firestore with Supabase Storage
  ///
  /// Uploads image to Supabase Storage bucket: 'detectable_images'
  Future<String> saveDetection({
    required String className,
    required double confidence,
    required List<Map<String, dynamic>> allResults,
    Uint8List? imageBytes,
    Map<String, dynamic>? metadata,
  }) async {
    if (currentUserId == null) {
      throw Exception('User not authenticated');
    }

    String? imageUrl;

    // Upload image to Supabase Storage if provided
    if (imageBytes != null) {
      imageUrl = await _uploadImageToSupabase(imageBytes);
    }

    // Convert results to DetectionResult objects
    final detectionResults = allResults
        .asMap()
        .entries
        .map((entry) => DetectionResult(
              className: entry.value['className'] ?? 'Unknown',
              confidence: (entry.value['confidence'] ?? 0.0).toDouble(),
              rank: entry.key + 1,
            ))
        .toList();

    // Create Detection object
    final detection = Detection(
      id: '', // Will be set by Firestore
      userId: currentUserId!,
      className: className,
      confidence: confidence,
      imageUrl: imageUrl,
      detectedAt: DateTime.now(),
      metadata: metadata,
      results: detectionResults,
    );

    // Save to Firestore
    final docRef = await _firestore
        .collection(_detectionsCollection)
        .add(detection.toMap());

    return docRef.id;
  }

  /// Upload image to Supabase Storage
  Future<String> _uploadImageToSupabase(Uint8List imageBytes) async {
    final userId = currentUserId!;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = '${userId}_$timestamp.jpg';

    try {
      // Upload to Supabase Storage bucket
      await _supabase.storage
          .from(_supabaseBucket)
          .uploadBinary(
            fileName,
            imageBytes,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: false,
            ),
          );

      // Get public URL
      final imageUrl = _supabase.storage
          .from(_supabaseBucket)
          .getPublicUrl(fileName);

      return imageUrl;
    } catch (e) {
      throw Exception('Failed to upload image to Supabase: $e');
    }
  }

  /// Get all detections for current user
  Stream<List<Detection>> getUserDetections() {
    if (currentUserId == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection(_detectionsCollection)
        .where('userId', isEqualTo: currentUserId)
        .orderBy('detectedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Detection.fromFirestore(doc))
            .toList());
  }

  /// Get detections with pagination
  Future<List<Detection>> getUserDetectionsPaginated({
    int limit = 20,
    DocumentSnapshot? startAfter,
  }) async {
    if (currentUserId == null) {
      return [];
    }

    Query query = _firestore
        .collection(_detectionsCollection)
        .where('userId', isEqualTo: currentUserId)
        .orderBy('detectedAt', descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => Detection.fromFirestore(doc)).toList();
  }

  /// Get detection by ID
  Future<Detection?> getDetectionById(String id) async {
    final doc = await _firestore
        .collection(_detectionsCollection)
        .doc(id)
        .get();

    if (!doc.exists) return null;
    return Detection.fromFirestore(doc);
  }

  /// Delete detection (including Supabase image)
  Future<void> deleteDetection(String id) async {
    // Get detection to check if image needs to be deleted
    final detection = await getDetectionById(id);

    // Delete from Firestore
    await _firestore.collection(_detectionsCollection).doc(id).delete();

    // Delete image from Supabase Storage if exists
    if (detection?.imageUrl != null) {
      try {
        // Extract filename from URL
        final fileName = _extractFileNameFromUrl(detection!.imageUrl!);

        if (fileName != null) {
          await _supabase.storage
              .from(_supabaseBucket)
              .remove([fileName]);
        }
      } catch (e) {
        // Image might not exist or already deleted
        print('Error deleting image from Supabase: $e');
      }
    }
  }

  /// Extract filename from Supabase public URL
  String? _extractFileNameFromUrl(String url) {
    try {
      // Supabase URL format: https://{project}.supabase.co/storage/v1/object/public/{bucket}/{filename}
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;

      // Find the bucket name and get everything after it
      final bucketIndex = pathSegments.indexOf(_supabaseBucket);
      if (bucketIndex != -1 && bucketIndex < pathSegments.length - 1) {
        // Join all segments after bucket name (in case filename has slashes)
        return pathSegments.sublist(bucketIndex + 1).join('/');
      }

      return null;
    } catch (e) {
      print('Error extracting filename from URL: $e');
      return null;
    }
  }

  /// Get detection statistics for dashboard
  Future<DetectionStats> getDetectionStats() async {
    if (currentUserId == null) {
      return DetectionStats.empty();
    }

    final snapshot = await _firestore
        .collection(_detectionsCollection)
        .where('userId', isEqualTo: currentUserId)
        .get();

    if (snapshot.docs.isEmpty) {
      return DetectionStats.empty();
    }

    final detections = snapshot.docs
        .map((doc) => Detection.fromFirestore(doc))
        .toList();

    // Calculate statistics
    final totalDetections = detections.length;
    final Map<String, int> classDistribution = {};
    double totalConfidence = 0.0;
    DateTime? lastDetection;
    final Map<String, int> detectionsPerDay = {};

    for (final detection in detections) {
      // Class distribution
      classDistribution[detection.className] =
          (classDistribution[detection.className] ?? 0) + 1;

      // Average confidence
      totalConfidence += detection.confidence;

      // Last detection
      if (lastDetection == null || detection.detectedAt.isAfter(lastDetection)) {
        lastDetection = detection.detectedAt;
      }

      // Detections per day
      final dateKey = _formatDateKey(detection.detectedAt);
      detectionsPerDay[dateKey] = (detectionsPerDay[dateKey] ?? 0) + 1;
    }

    // Find most detected class
    String mostDetectedClass = 'N/A';
    int maxCount = 0;
    classDistribution.forEach((className, count) {
      if (count > maxCount) {
        maxCount = count;
        mostDetectedClass = className;
      }
    });

    return DetectionStats(
      totalDetections: totalDetections,
      classDistribution: classDistribution,
      averageConfidence: totalConfidence / totalDetections,
      mostDetectedClass: mostDetectedClass,
      lastDetection: lastDetection,
      detectionsPerDay: detectionsPerDay,
    );
  }

  /// Get detections within date range
  Future<List<Detection>> getDetectionsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (currentUserId == null) {
      return [];
    }

    final snapshot = await _firestore
        .collection(_detectionsCollection)
        .where('userId', isEqualTo: currentUserId)
        .where('detectedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('detectedAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('detectedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => Detection.fromFirestore(doc)).toList();
  }

  /// Get detections by class name
  Stream<List<Detection>> getDetectionsByClass(String className) {
    if (currentUserId == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection(_detectionsCollection)
        .where('userId', isEqualTo: currentUserId)
        .where('className', isEqualTo: className)
        .orderBy('detectedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Detection.fromFirestore(doc))
            .toList());
  }

  /// Format date for grouping
  String _formatDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Get recent detections (last 7 days)
  Future<List<Detection>> getRecentDetections() async {
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    return getDetectionsByDateRange(
      startDate: sevenDaysAgo,
      endDate: DateTime.now(),
    );
  }

  /// Delete all images for a user from Supabase (useful for cleanup)
  Future<void> deleteAllUserImages() async {
    if (currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      // List all files in the bucket
      final files = await _supabase.storage
          .from(_supabaseBucket)
          .list();

      // Filter files that belong to current user (files starting with userId_)
      final userFiles = files
          .where((file) => file.name.startsWith('${currentUserId}_'))
          .map((file) => file.name)
          .toList();

      if (userFiles.isNotEmpty) {
        await _supabase.storage
            .from(_supabaseBucket)
            .remove(userFiles);
      }
    } catch (e) {
      print('Error deleting user images: $e');
    }
  }
}
