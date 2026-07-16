import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/echo_errors.dart';
import '../../data/repositories/connection_repository_impl.dart';
import '../../domain/entities/connection_entity.dart';
import '../../domain/repositories/connection_repository.dart';

part 'connection_event.dart';
part 'connection_state.dart';

class ConnectionBloc extends Bloc<ConnectionEvent, ConnectionState> {
  ConnectionBloc(this._repository) : super(const ConnectionInitial()) {
    on<ConnectionLoadRequested>(_onLoad);
    on<ConnectionQrConnectRequested>(_onQrConnect);
  }

  final ConnectionRepository _repository;

  Future<void> _onLoad(ConnectionLoadRequested event, Emitter<ConnectionState> emit) async {
    final previous = state;
    if (previous is ConnectionLoaded) {
      emit(previous.copyWith(isRefreshing: true));
    } else {
      emit(const ConnectionLoading());
    }

    try {
      final connections = await _repository.getConnections();
      emit(ConnectionLoaded(connections: connections));
    } catch (error) {
      emit(ConnectionFailure(friendlySupabaseError(error)));
    }
  }

  Future<void> _onQrConnect(ConnectionQrConnectRequested event, Emitter<ConnectionState> emit) async {
    final userId = ConnectionRepositoryImpl.parseUserIdFromQr(event.qrPayload);
    if (userId == null) {
      emit(const ConnectionFailure('Invalid Echo QR code. Ask your friend to open Profile → Connect.'));
      return;
    }

    emit(const ConnectionConnecting());
    try {
      final connection = await _repository.connectWithUser(userId);
      final connections = await _repository.getConnections();
      emit(ConnectionConnected(connection: connection, connections: connections));
    } catch (error) {
      emit(ConnectionFailure(friendlySupabaseError(error)));
    }
  }
}
