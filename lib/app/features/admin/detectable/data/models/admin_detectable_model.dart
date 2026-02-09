import 'package:ripeness_detection_app/app/features/admin/detectable/domain/entities/detectable.dart';

class AdminDetectableModel extends Detectable {
  const AdminDetectableModel({
    required super.uid,
    required super.userId,
    required super.name,
    required super.appearance,
    required super.dayFrom,
    required super.dayTo,
    required super.scientificName,
    required super.description,
    required super.createdAt,
    super.daysToRot,
    super.thumbnailUrl,
    super.imageUrls,
    super.likes,
    super.views,
  });

  factory AdminDetectableModel.fromJson(Map<String, dynamic> json) {
  return AdminDetectableModel(
    uid: json['uid'] as String?,
    userId: json['userId'] as String?,
    name: json['name'] as String,
    scientificName: json['scientificName'] as String,
    description: json['description'] as String,
    appearance: json['appearance'] as String?,
    thumbnailUrl: json['thumbnailUrl'] as String?,
    imageUrls: (json['imageUrls'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList(),
    likes: (json['likes'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList(),
    views: (json['views'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList(),
    dayFrom: (json['dayFrom'] as num).toInt(),
    dayTo: (json['dayTo'] as num).toInt(),
    daysToRot: json['daysToRot'] == null
        ? null
        : (json['daysToRot'] as num).toInt(),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}


  Map<String, dynamic> toJson() {
  return {
    'uid': uid,
    'userId': userId,
    'name': name,
    'scientificName': scientificName,
    'description': description,
    'appearance': appearance,
    'thumbnailUrl': thumbnailUrl,
    'imageUrls': imageUrls,
    'likes': likes,
    'views': views,
    'dayFrom': dayFrom,
    'dayTo': dayTo,
    'daysToRot': daysToRot,
    'createdAt': createdAt.toIso8601String(),
  };
}


  @override
  AdminDetectableModel copyWith({
    String? uid,
    String? userId,
    String? thumbnailUrl,
    List<String>? imageUrls,
    String? name,
    String? appearance,
    int? dayFrom,
    int? dayTo,
    String? scientificName,
    String? description,
    DateTime? createdAt,
    int? daysToRot,
    List<String>? likes,
    List<String>? views,
  }) {
    return AdminDetectableModel(
      uid: uid ?? this.uid,
      userId: userId ?? this.userId,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      imageUrls: imageUrls ?? this.imageUrls,
      name: name ?? this.name,
      appearance: appearance ?? this.appearance,
      dayFrom: dayFrom ?? this.dayFrom,
      dayTo: dayTo ?? this.dayTo,
      scientificName: scientificName ?? this.scientificName,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      daysToRot: daysToRot ?? this.daysToRot,
      likes: likes ?? this.likes,
      views: views ?? this.views,
    );
  }
}
