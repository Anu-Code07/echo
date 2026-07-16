import 'package:equatable/equatable.dart';

class MemoryEntity extends Equatable {
  const MemoryEntity({
    required this.id,
    required this.userId,
    required this.type,
    required this.caption,
    required this.createdAt,
    this.sourcePostId,
    this.albumId,
    this.mood,
    this.locationName,
    this.mediaUrl,
    this.aiTags = const [],
    this.isPrivate = false,
  });

  final String id;
  final String userId;
  final String? sourcePostId;
  final String? albumId;
  final String type;
  final String caption;
  final String? mood;
  final String? locationName;
  final String? mediaUrl;
  final List<String> aiTags;
  final bool isPrivate;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        userId,
        sourcePostId,
        albumId,
        type,
        caption,
        mood,
        locationName,
        mediaUrl,
        aiTags,
        isPrivate,
        createdAt,
      ];
}
