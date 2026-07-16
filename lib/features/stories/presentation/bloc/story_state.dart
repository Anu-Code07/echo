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
  const StoryLoaded({required this.groups});

  final List<StoryGroupEntity> groups;

  @override
  List<Object?> get props => [groups];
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
