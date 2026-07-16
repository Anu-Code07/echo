import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/echo_errors.dart';
import '../../domain/entities/story_entity.dart';
import '../../domain/repositories/story_repository.dart';

part 'story_event.dart';
part 'story_state.dart';

class StoryBloc extends Bloc<StoryEvent, StoryState> {
  StoryBloc(this._repository) : super(const StoryInitial()) {
    on<StoryLoadRequested>(_onLoad);
    on<StoryOptimisticAdded>(_onOptimisticAdded);
    on<StoryOptimisticResolved>(_onOptimisticResolved);
    on<StoryHighlightDismissed>(_onHighlightDismissed);
  }

  final StoryRepository _repository;

  Future<void> _onLoad(StoryLoadRequested event, Emitter<StoryState> emit) async {
    final previous = state;
    if (previous is! StoryLoaded && previous is! StoryEmpty) {
      emit(const StoryLoading());
    }
    try {
      final groups = await _repository.getActiveStoryGroups();
      if (groups.isEmpty) {
        // Keep optimistic own stories if any.
        if (previous is StoryLoaded && previous.groups.any((g) => g.isOwn && g.stories.any((s) => s.id.startsWith('local_')))) {
          return;
        }
        emit(const StoryEmpty());
        return;
      }
      emit(_loadedFrom(groups));
    } catch (error) {
      if (previous is StoryLoaded) return;
      emit(StoryFailure(friendlySupabaseError(error)));
    }
  }

  StoryLoaded _loadedFrom(List<StoryGroupEntity> groups, {bool highlight = false}) {
    final prev = state;
    final keepHighlight = highlight ||
        (prev is StoryLoaded && prev.highlightOwnStories && groups.any((g) => g.isOwn && g.stories.isNotEmpty));
    return StoryLoaded(groups: groups, highlightOwnStories: keepHighlight);
  }

  void _onHighlightDismissed(StoryHighlightDismissed event, Emitter<StoryState> emit) {
    final current = state;
    if (current is! StoryLoaded || !current.highlightOwnStories) return;
    emit(StoryLoaded(groups: current.groups, highlightOwnStories: false));
  }

  void _onOptimisticAdded(StoryOptimisticAdded event, Emitter<StoryState> emit) {
    final story = event.story;
    final current = state;
    final groups = current is StoryLoaded ? [...current.groups] : <StoryGroupEntity>[];

    final ownIndex = groups.indexWhere((g) => g.isOwn || g.authorId == 'me');
    if (ownIndex >= 0) {
      final own = groups[ownIndex];
      groups[ownIndex] = StoryGroupEntity(
        authorId: own.authorId,
        authorName: own.authorName,
        avatarUrl: own.avatarUrl,
        isOwn: true,
        stories: [...own.stories, story],
      );
    } else {
      groups.insert(
        0,
        StoryGroupEntity(
          authorId: 'me',
          authorName: 'You',
          isOwn: true,
          stories: [story],
        ),
      );
    }
    emit(_loadedFrom(groups, highlight: true));
  }

  void _onOptimisticResolved(StoryOptimisticResolved event, Emitter<StoryState> emit) {
    if (event.errorMessage != null) {
      final current = state;
      if (current is! StoryLoaded) return;
      final groups = current.groups
          .map(
            (g) => StoryGroupEntity(
              authorId: g.authorId,
              authorName: g.authorName,
              avatarUrl: g.avatarUrl,
              isOwn: g.isOwn,
              stories: g.stories.where((s) => s.id != event.localId).toList(),
            ),
          )
          .where((g) => g.stories.isNotEmpty)
          .toList();
      emit(groups.isEmpty ? const StoryEmpty() : _loadedFrom(groups));
      return;
    }

    // Replace local with server version via reload for correctness.
    add(const StoryLoadRequested());
  }
}
