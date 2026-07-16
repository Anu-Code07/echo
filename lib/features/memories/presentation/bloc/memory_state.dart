part of 'memory_bloc.dart';

sealed class MemoryState extends Equatable {
  const MemoryState();

  @override
  List<Object?> get props => [];
}

final class MemoryInitial extends MemoryState {
  const MemoryInitial();
}

final class MemoryLoading extends MemoryState {
  const MemoryLoading();
}

final class MemoryLoaded extends MemoryState {
  const MemoryLoaded({required this.memories, required this.albums});

  final List<MemoryEntity> memories;
  final List<AlbumEntity> albums;

  @override
  List<Object?> get props => [memories, albums];
}

final class MemoryEmpty extends MemoryState {
  const MemoryEmpty();
}

final class MemoryFailure extends MemoryState {
  const MemoryFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
