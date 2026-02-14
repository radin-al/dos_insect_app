import 'package:cloud_firestore/cloud_firestore.dart';

/// Entity model for image detection results
///
/// Stores all detection data including image metadata,
/// classification results, and timestamps for analytics
class Detection {
  final String id;
  final String userId;
  final String className;
  final double confidence;
  final String? imageUrl; // Optional: URL if image is stored in Firebase Storage
  final DateTime detectedAt;
  final Map<String, dynamic>? metadata; // Additional detection metadata
  final List<DetectionResult> results; // All classification results

  Detection({
    required this.id,
    required this.userId,
    required this.className,
    required this.confidence,
    this.imageUrl,
    required this.detectedAt,
    this.metadata,
    required this.results,
  });

  /// Convert Detection to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'className': className,
      'confidence': confidence,
      'imageUrl': imageUrl,
      'detectedAt': Timestamp.fromDate(detectedAt),
      'metadata': metadata,
      'results': results.map((r) => r.toMap()).toList(),
    };
  }

  /// Create Detection from Firestore document
  factory Detection.fromMap(String id, Map<String, dynamic> map) {
    return Detection(
      id: id,
      userId: map['userId'] ?? '',
      className: map['className'] ?? 'Unknown',
      confidence: (map['confidence'] ?? 0.0).toDouble(),
      imageUrl: map['imageUrl'],
      detectedAt: (map['detectedAt'] as Timestamp).toDate(),
      metadata: map['metadata'],
      results: (map['results'] as List<dynamic>?)
              ?.map((r) => DetectionResult.fromMap(r as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Create Detection from Firestore DocumentSnapshot
  factory Detection.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Detection.fromMap(doc.id, data);
  }

  /// Copy with method for creating modified instances
  Detection copyWith({
    String? id,
    String? userId,
    String? className,
    double? confidence,
    String? imageUrl,
    DateTime? detectedAt,
    Map<String, dynamic>? metadata,
    List<DetectionResult>? results,
  }) {
    return Detection(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      className: className ?? this.className,
      confidence: confidence ?? this.confidence,
      imageUrl: imageUrl ?? this.imageUrl,
      detectedAt: detectedAt ?? this.detectedAt,
      metadata: metadata ?? this.metadata,
      results: results ?? this.results,
    );
  }
}

/// Individual detection result within a classification
class DetectionResult {
  final String className;
  final double confidence;
  final int rank; // Position in results (1st, 2nd, 3rd, etc.)

  DetectionResult({
    required this.className,
    required this.confidence,
    required this.rank,
  });

  Map<String, dynamic> toMap() {
    return {
      'className': className,
      'confidence': confidence,
      'rank': rank,
    };
  }

  factory DetectionResult.fromMap(Map<String, dynamic> map) {
    return DetectionResult(
      className: map['className'] ?? 'Unknown',
      confidence: (map['confidence'] ?? 0.0).toDouble(),
      rank: map['rank'] ?? 0,
    );
  }
}

/// Statistics model for analytics dashboard
class DetectionStats {
  final int totalDetections;
  final Map<String, int> classDistribution;
  final double averageConfidence;
  final String mostDetectedClass;
  final DateTime? lastDetection;
  final Map<String, int> detectionsPerDay; // For time-series charts

  DetectionStats({
    required this.totalDetections,
    required this.classDistribution,
    required this.averageConfidence,
    required this.mostDetectedClass,
    this.lastDetection,
    required this.detectionsPerDay,
  });

  factory DetectionStats.empty() {
    return DetectionStats(
      totalDetections: 0,
      classDistribution: {},
      averageConfidence: 0.0,
      mostDetectedClass: 'N/A',
      detectionsPerDay: {},
    );
  }
}
