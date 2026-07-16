import 'package:equatable/equatable.dart';

class PostReactionEntity extends Equatable {
  const PostReactionEntity({
    required this.authorId,
    required this.emoji,
  });

  final String authorId;
  final String emoji;

  @override
  List<Object?> get props => [authorId, emoji];
}
