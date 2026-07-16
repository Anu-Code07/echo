import 'package:equatable/equatable.dart';

class StoryEntity extends Equatable {
  const StoryEntity({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.type,
    required this.mediaUrl,
    required this.createdAt,
    required this.expiresAt,
    this.avatarUrl,
    this.caption = '',
  });

  final String id;
  final String authorId;
  final String authorName;
  final String? avatarUrl;
  final String type;
  final String mediaUrl;
  final String caption;
  final DateTime createdAt;
  final DateTime expiresAt;

  @override
  List<Object?> get props => [id, authorId, authorName, avatarUrl, type, mediaUrl, caption, createdAt, expiresAt];
}

class StoryGroupEntity extends Equatable {
  const StoryGroupEntity({
    required this.authorId,
    required this.authorName,
    required this.stories,
    this.avatarUrl,
    this.isOwn = false,
  });

  final String authorId;
  final String authorName;
  final String? avatarUrl;
  final List<StoryEntity> stories;
  final bool isOwn;

  bool get hasActiveStories => stories.isNotEmpty;

  @override
  List<Object?> get props => [authorId, authorName, avatarUrl, stories, isOwn];
}
