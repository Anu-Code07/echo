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
    on<FeedReactionAdded>(_onReactionAdded);
    on<FeedArchiveExpiredRequested>(_onArchiveExpired);
  }

  final PostRepository _postRepository;
  final CircleRepository _circleRepository;

  Future<void> _onLoad(FeedLoadRequested event, Emitter<FeedState> emit) async {
    emit(const FeedLoading());
    try {
      final results = await Future.wait([
        _postRepository.getMyActivePosts(),
        _postRepository.getFriendsActivePosts(),
        _circleRepository.getCircles(),
      ]);
      final myPosts = results[0] as List<PostEntity>;
      final friendsPosts = results[1] as List<PostEntity>;
      final circles = results[2] as List<CircleEntity>;

      if (myPosts.isEmpty && friendsPosts.isEmpty) {
        emit(FeedEmpty(circles: circles));
        return;
      }
      emit(FeedLoaded(myPosts: myPosts, friendsPosts: friendsPosts, circles: circles));
    } catch (error) {
      emit(FeedFailure(friendlySupabaseError(error)));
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
    add(const FeedLoadRequested());
  }
}
