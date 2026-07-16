part of 'map_bloc.dart';

sealed class MapState extends Equatable {
  const MapState();

  @override
  List<Object?> get props => [];
}

final class MapInitial extends MapState {
  const MapInitial();
}

final class MapLoading extends MapState {
  const MapLoading();
}

final class MapLoaded extends MapState {
  const MapLoaded({required this.pins});

  final List<MemoryPin> pins;

  @override
  List<Object?> get props => [pins];
}

final class MapEmpty extends MapState {
  const MapEmpty();
}

final class MapFailure extends MapState {
  const MapFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
