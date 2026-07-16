part of 'feed_bloc.dart';

sealed class FeedState extends Equatable {
  const FeedState();

  @override
  List<Object?> get props => [];
}

final class FeedInitial extends FeedState {
  const FeedInitial();
}

final class FeedLoading extends FeedState {
  const FeedLoading();
}

final class FeedLoaded extends FeedState {
  const FeedLoaded({
    required this.myPosts,
    required this.friendsPosts,
    required this.circles,
  });

  final List<PostEntity> myPosts;
  final List<PostEntity> friendsPosts;
  final List<CircleEntity> circles;

  @override
  List<Object?> get props => [myPosts, friendsPosts, circles];
}

final class FeedEmpty extends FeedState {
  const FeedEmpty({this.circles = const []});

  final List<CircleEntity> circles;

  @override
  List<Object?> get props => [circles];
}

final class FeedFailure extends FeedState {
  const FeedFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
