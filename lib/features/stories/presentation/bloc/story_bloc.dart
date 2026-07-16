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
  }

  final StoryRepository _repository;

  Future<void> _onLoad(StoryLoadRequested event, Emitter<StoryState> emit) async {
    emit(const StoryLoading());
    try {
      final groups = await _repository.getActiveStoryGroups();
      if (groups.isEmpty) {
        emit(const StoryEmpty());
        return;
      }
      emit(StoryLoaded(groups: groups));
    } catch (error) {
      emit(StoryFailure(friendlySupabaseError(error)));
    }
  }
}
