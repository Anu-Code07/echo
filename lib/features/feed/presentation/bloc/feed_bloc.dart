import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/echo_errors.dart';
import '../../domain/entities/circle_entity.dart';
import '../../domain/entities/post_entity.dart';
import '../../domain/repositories/circle_repository.dart';
import '../../domain/repositories/post_repository.dart';

part 'feed_event.dart';
part 'feed_state.dart';

class FeedBloc extends Bloc<FeedEvent, FeedState> {
  FeedBloc(this._postRepository, this._circleRepository) : super(const FeedInitial()) {
    on<FeedLoadRequested>(_onLoad);
    on<FeedOptimisticPostAdded>(_onOptimisticAdded);
    on<FeedOptimisticPostResolved>(_onOptimisticResolved);
    on<FeedReactionAdded>(_onReactionAdded);
    on<FeedArchiveExpiredRequested>(_onArchiveExpired);
  }

  final PostRepository _postRepository;
  final CircleRepository _circleRepository;

  Future<void> _onLoad(FeedLoadRequested event, Emitter<FeedState> emit) async {
    final previous = state;
    if (event.force || (previous is! FeedLoaded && previous is! FeedEmpty)) {
      emit(const FeedLoading());
    }

    try {
      final results = await Future.wait([
        _postRepository.getMyActivePosts(),
        _postRepository.getFriendsActivePosts(),
        _circleRepository.getCircles(),
      ]);
      final myPosts = results[0] as List<PostEntity>;
      final friendsPosts = results[1] as List<PostEntity>;
      final circles = results[2] as List<CircleEntity>;

      // Preserve in-flight optimistic posts until upload settles.
      final optimistic = previous is FeedLoaded
          ? previous.myPosts.where((p) => p.id.startsWith('local_')).toList()
          : <PostEntity>[];
      final mergedMine = [
        ...optimistic.where((o) => !myPosts.any((p) => p.caption == o.caption && p.mediaUrl == o.mediaUrl)),
        ...myPosts,
      ];

      if (mergedMine.isEmpty && friendsPosts.isEmpty) {
        emit(FeedEmpty(circles: circles));
        return;
      }
      emit(FeedLoaded(myPosts: mergedMine, friendsPosts: friendsPosts, circles: circles));
    } catch (error) {
      if (event.force || previous is! FeedLoaded) {
        emit(FeedFailure(friendlySupabaseError(error)));
        return;
      }
      // Soft-fail background refresh: keep cache.
    }
  }

  void _onOptimisticAdded(FeedOptimisticPostAdded event, Emitter<FeedState> emit) {
    final current = state;
    final circles = switch (current) {
      FeedLoaded(:final circles) => circles,
      FeedEmpty(:final circles) => circles,
      _ => <CircleEntity>[],
    };
    final existing = current is FeedLoaded ? current.myPosts : <PostEntity>[];
    final friends = current is FeedLoaded ? current.friendsPosts : <PostEntity>[];
    emit(FeedLoaded(
      myPosts: [event.post, ...existing.where((p) => p.id != event.post.id)],
      friendsPosts: friends,
      circles: circles,
    ));
  }

  void _onOptimisticResolved(FeedOptimisticPostResolved event, Emitter<FeedState> emit) {
    final current = state;
    if (current is! FeedLoaded) {
      if (event.post != null) add(const FeedLoadRequested());
      return;
    }

    if (event.errorMessage != null) {
      emit(FeedLoaded(
        myPosts: current.myPosts.where((p) => p.id != event.localId).toList(),
        friendsPosts: current.friendsPosts,
        circles: current.circles,
      ));
      return;
    }

    if (event.post != null) {
      emit(FeedLoaded(
        myPosts: [
          event.post!,
          ...current.myPosts.where((p) => p.id != event.localId && p.id != event.post!.id),
        ],
        friendsPosts: current.friendsPosts,
        circles: current.circles,
      ));
    }
  }

  Future<void> _onReactionAdded(FeedReactionAdded event, Emitter<FeedState> emit) async {
    final current = state;
    if (current is! FeedLoaded) return;

    try {
      await _postRepository.addReaction(postId: event.postId, emoji: event.emoji);
      final myPosts = await _postRepository.getMyActivePosts();
      final friendsPosts = await _postRepository.getFriendsActivePosts();
      emit(FeedLoaded(myPosts: myPosts, friendsPosts: friendsPosts, circles: current.circles));
    } catch (error) {
      emit(FeedFailure(friendlySupabaseError(error)));
    }
  }

  Future<void> _onArchiveExpired(FeedArchiveExpiredRequested event, Emitter<FeedState> emit) async {
    try {
      await _postRepository.archiveExpired();
    } catch (_) {
      // Housekeeping should never block the feed.
    }
    add(const FeedLoadRequested(force: true));
  }
}
