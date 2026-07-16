import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/album_entity.dart';
import '../../domain/entities/memory_entity.dart';
import '../../domain/repositories/memory_repository.dart';

part 'memory_event.dart';
part 'memory_state.dart';

class MemoryBloc extends Bloc<MemoryEvent, MemoryState> {
  MemoryBloc(this._repository) : super(const MemoryInitial()) {
    on<MemoryLoadRequested>(_onLoad);
  }

  final MemoryRepository _repository;

  Future<void> _onLoad(MemoryLoadRequested event, Emitter<MemoryState> emit) async {
    emit(const MemoryLoading());
    try {
      final results = await Future.wait([
        _repository.getMemories(),
        _repository.getAlbums(),
      ]);
      final memories = results[0] as List<MemoryEntity>;
      final albums = results[1] as List<AlbumEntity>;

      if (memories.isEmpty && albums.isEmpty) {
        emit(const MemoryEmpty());
        return;
      }
      emit(MemoryLoaded(memories: memories, albums: albums));
    } catch (error) {
      emit(MemoryFailure(error.toString()));
    }
  }
}
