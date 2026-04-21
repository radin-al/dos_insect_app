import 'package:timeago/timeago.dart' as timeago;

class Detectable {
  final String? uid;
  final String? userId;
  final String? thumbnailUrl;
  final List<String> imageUrls;
  final String name;
  final String localName;
  final String behavior;
  final String habitat;
  final String specificLocation;
  final String scientificName;
  final String description;
  final String? appearance;
  final String slug;
  final bool isActiveForDetection;
  final DateTime createdAt;

  const Detectable({
    this.uid,
    this.userId,
    this.thumbnailUrl,
    this.appearance,
    this.imageUrls = const [],
    required this.name,
    required this.behavior,
    required this.localName,
    required this.habitat,
    required this.specificLocation,
    required this.slug,
    required this.isActiveForDetection,
    required this.scientificName,
    required this.description,
    required this.createdAt,
  });

  Detectable copyWith({
    String? uid,
    String? userId,
    String? thumbnailUrl,
    List<String>? imageUrls,
    List<String>? likes,
    List<String>? views,
    String? name,
    String? behavior,
    String? localName,
    String? habitat,
    String? specificLocation,
    String? scientificName,
    String? description,
    String? appearance,
    String? slug,
    bool? isActiveForDetection,
    int? dayFrom,
    int? dayTo,
    int? daysToRot,
    DateTime? createdAt,
  }) {
    return Detectable(
      uid: uid ?? this.uid,
      userId: userId ?? this.userId,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      imageUrls: imageUrls ?? this.imageUrls,
      name: name ?? this.name,
      localName: localName ?? this.localName,
      specificLocation: specificLocation ?? this.specificLocation,
      habitat: habitat ?? this.habitat,
      behavior: behavior ?? this.behavior,
      scientificName: scientificName ?? this.scientificName,
      description: description ?? this.description,
      appearance: appearance ?? this.appearance,
      isActiveForDetection: isActiveForDetection ?? this.isActiveForDetection,
      slug: slug ?? this.slug,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get timeAgo => timeago.format(createdAt, locale: 'en');
}
