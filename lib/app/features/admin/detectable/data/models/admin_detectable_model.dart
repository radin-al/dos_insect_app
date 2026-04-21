import 'package:dos_insect_app/app/features/admin/detectable/domain/entities/detectable.dart';

class DetectableModel extends Detectable {
  const DetectableModel({
    required super.uid,
    required super.userId,
    required super.name,
    required super.appearance,
    required super.slug,
    required super.isActiveForDetection,
    required super.scientificName,
    required super.description,
    required super.createdAt,
    super.thumbnailUrl,
    super.imageUrls,
    required super.behavior,
    required super.localName,
    required super.habitat,
    required super.specificLocation,
  });

  factory DetectableModel.fromJson(Map<String, dynamic> json) {
    return DetectableModel(
      uid: json['uid'] as String?,
      userId: json['userId'] as String?,
      name: json['name'] as String,
      behavior: json['behavior'] as String,
      localName: json['localName'] as String,
      habitat: json['habitat'] as String,
      specificLocation: json['specificLocation'] as String,
      scientificName: json['scientificName'] as String,
      description: json['description'] as String,
      appearance: json['appearance'] as String?,
      slug: json['slug'] as String,
      isActiveForDetection: json['isActiveForDetection'] as bool,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      imageUrls: (json['imageUrls'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'userId': userId,
      'name': name,
      'behavior': behavior,
      'localName': localName,
      'specificLocation': specificLocation,
      'habitat': habitat,
      'scientificName': scientificName,
      'description': description,
      'appearance': appearance,
      'slug': slug,
      'isActiveForDetection': isActiveForDetection,
      'thumbnailUrl': thumbnailUrl,
      'imageUrls': imageUrls,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  DetectableModel copyWith({
    String? uid,
    String? userId,
    String? thumbnailUrl,
    List<String>? imageUrls,
    String? name,
    String? appearance,
    String? slug,
    bool? isActiveForDetection,
    int? dayFrom,
    int? dayTo,
    String? scientificName,
    String? description,
    DateTime? createdAt,
    int? daysToRot,
    List<String>? likes,
    List<String>? views,
    String? habitat,
    String? specificLocation,
    String? localName,
    String? behavior
  }) {
    return DetectableModel(
      uid: uid ?? this.uid,
      userId: userId ?? this.userId,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      imageUrls: imageUrls ?? this.imageUrls,
      name: name ?? this.name,
      habitat: habitat ?? this.habitat,
      specificLocation: specificLocation ?? this.specificLocation,
      localName: localName ?? this.localName,
      behavior: behavior ?? this.behavior,
      appearance: appearance ?? this.appearance,
      slug: slug ?? this.slug,
      isActiveForDetection: isActiveForDetection ?? this.isActiveForDetection,
      scientificName: scientificName ?? this.scientificName,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
