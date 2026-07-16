part of 'story_bloc.dart';

sealed class StoryState extends Equatable {
  const StoryState();

  @override
  List<Object?> get props => [];
}

final class StoryInitial extends StoryState {
  const StoryInitial();
}

final class StoryLoading extends StoryState {
  const StoryLoading();
}

final class StoryLoaded extends StoryState {
  const StoryLoaded({required this.groups, this.highlightOwnStories = false});

  final List<StoryGroupEntity> groups;
  final bool highlightOwnStories;

  int get ownStoryCount {
    final own = groups.where((g) => g.isOwn).firstOrNull;
    return own?.stories.length ?? 0;
  }

  StoryGroupEntity? get ownGroup => groups.where((g) => g.isOwn).firstOrNull;

  @override
  List<Object?> get props => [groups, highlightOwnStories];
}

final class StoryEmpty extends StoryState {
  const StoryEmpty();
}

final class StoryFailure extends StoryState {
  const StoryFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
