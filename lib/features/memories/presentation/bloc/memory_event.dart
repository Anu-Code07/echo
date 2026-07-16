part of 'memory_bloc.dart';

sealed class MemoryEvent extends Equatable {
  const MemoryEvent();

  @override
  List<Object?> get props => [];
}

final class MemoryLoadRequested extends MemoryEvent {
  const MemoryLoadRequested();
}
