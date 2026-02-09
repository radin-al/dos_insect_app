import 'package:timeago/timeago.dart' as timeago;

class UserDetectable {
  final String? uid;
  final String? userId;
  final String? thumbnailUrl;
  final List<String> imageUrls;
  final List<String> likes;
  final List<String> views;

  final String name;
  final String scientificName;
  final String description;
  final String? appearance;

  final int dayFrom;
  final int dayTo;
  final int? daysToRot;

  final DateTime createdAt;

  const UserDetectable({
    this.uid,
    this.userId,
    this.thumbnailUrl,
    this.appearance,
    this.daysToRot,
    this.imageUrls = const [],
    this.likes = const [],
    this.views = const [],
    required this.name,
    required this.scientificName,
    required this.description,
    required this.dayFrom,
    required this.dayTo,
    required this.createdAt,
  });

  UserDetectable copyWith({
    String? uid,
    String? userId,
    String? thumbnailUrl,
    List<String>? imageUrls,
    List<String>? likes,
    List<String>? views,
    String? name,
    String? scientificName,
    String? description,
    String? appearance,
    int? dayFrom,
    int? dayTo,
    int? daysToRot,
    DateTime? createdAt,
  }) {
    return UserDetectable(
      uid: uid ?? this.uid,
      userId: userId ?? this.userId,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      imageUrls: imageUrls ?? this.imageUrls,
      likes: likes ?? this.likes,
      views: views ?? this.views,
      name: name ?? this.name,
      scientificName: scientificName ?? this.scientificName,
      description: description ?? this.description,
      appearance: appearance ?? this.appearance,
      dayFrom: dayFrom ?? this.dayFrom,
      dayTo: dayTo ?? this.dayTo,
      daysToRot: daysToRot ?? this.daysToRot,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get timeAgo => timeago.format(createdAt, locale: 'en');
}
