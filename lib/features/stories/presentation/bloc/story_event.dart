part of 'story_bloc.dart';

sealed class StoryEvent extends Equatable {
  const StoryEvent();

  @override
  List<Object?> get props => [];
}

final class StoryLoadRequested extends StoryEvent {
  const StoryLoadRequested();
}

final class StoryOptimisticAdded extends StoryEvent {
  const StoryOptimisticAdded(this.story);

  final StoryEntity story;

  @override
  List<Object?> get props => [story];
}

final class StoryOptimisticResolved extends StoryEvent {
  const StoryOptimisticResolved({
    required this.localId,
    this.story,
    this.errorMessage,
  });

  final String localId;
  final StoryEntity? story;
  final String? errorMessage;

  @override
  List<Object?> get props => [localId, story, errorMessage];
}

final class StoryHighlightDismissed extends StoryEvent {
  const StoryHighlightDismissed();
}
