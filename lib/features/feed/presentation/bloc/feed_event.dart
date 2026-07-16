part of 'feed_bloc.dart';

sealed class FeedEvent extends Equatable {
  const FeedEvent();

  @override
  List<Object?> get props => [];
}

final class FeedLoadRequested extends FeedEvent {
  const FeedLoadRequested();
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
