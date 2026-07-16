part of 'feed_bloc.dart';

sealed class FeedEvent extends Equatable {
  const FeedEvent();

  @override
  List<Object?> get props => [];
}

final class FeedLoadRequested extends FeedEvent {
  const FeedLoadRequested({this.force = false});

  /// When true, show loading and surface errors even if feed was already loaded.
  final bool force;

  @override
  List<Object?> get props => [force];
}

final class FeedOptimisticPostAdded extends FeedEvent {
  const FeedOptimisticPostAdded(this.post);

  final PostEntity post;

  @override
  List<Object?> get props => [post];
}

final class FeedOptimisticPostResolved extends FeedEvent {
  const FeedOptimisticPostResolved({
    required this.localId,
    this.post,
    this.errorMessage,
  });

  final String localId;
  final PostEntity? post;
  final String? errorMessage;

  @override
  List<Object?> get props => [localId, post, errorMessage];
}

final class FeedReactionAdded extends FeedEvent {
  const FeedReactionAdded({required this.postId, required this.emoji});

  final String postId;
  final String emoji;

  @override
  List<Object?> get props => [postId, emoji];
}

final class FeedArchiveExpiredRequested extends FeedEvent {
  const FeedArchiveExpiredRequested();
}
