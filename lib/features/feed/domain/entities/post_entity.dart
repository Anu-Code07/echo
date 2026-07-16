import 'package:equatable/equatable.dart';

import 'post_reaction_entity.dart';

class PostEntity extends Equatable {
  const PostEntity({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.caption,
    required this.type,
    required this.createdAt,
    required this.expiresAt,
    this.mood,
    this.locationName,
    this.mediaUrl,
    this.reactions = const [],
  });

  final String id;
  final String authorId;
  final String authorName;
  final String caption;
  final String? mood;
  final String? locationName;
  final String type;
  final String? mediaUrl;
  final DateTime createdAt;
  final DateTime expiresAt;
  final List<PostReactionEntity> reactions;

  @override
  List<Object?> get props => [
        id,
        authorId,
        authorName,
        caption,
        mood,
        locationName,
        type,
        mediaUrl,
        createdAt,
        expiresAt,
        reactions,
      ];
}
