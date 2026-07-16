import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/memory_pin.dart';
import '../../domain/repositories/map_repository.dart';

part 'map_event.dart';
part 'map_state.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc(this._repository) : super(const MapInitial()) {
    on<MapLoadRequested>(_onLoad);
  }

  final MapRepository _repository;

  Future<void> _onLoad(MapLoadRequested event, Emitter<MapState> emit) async {
    emit(const MapLoading());
    try {
      final pins = await _repository.getMemoryPins();
      if (pins.isEmpty) {
        emit(const MapEmpty());
        return;
      }
      emit(MapLoaded(pins: pins));
    } catch (error) {
      emit(MapFailure(error.toString()));
    }
  }
}
