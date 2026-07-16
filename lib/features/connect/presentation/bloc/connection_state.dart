part of 'connection_bloc.dart';

sealed class ConnectionState extends Equatable {
  const ConnectionState();

  @override
  List<Object?> get props => [];
}

final class ConnectionInitial extends ConnectionState {
  const ConnectionInitial();
}

final class ConnectionLoading extends ConnectionState {
  const ConnectionLoading();
}

final class ConnectionConnecting extends ConnectionState {
  const ConnectionConnecting();
}

final class ConnectionLoaded extends ConnectionState {
  const ConnectionLoaded({required this.connections, this.isRefreshing = false});

  final List<ConnectionEntity> connections;
  final bool isRefreshing;

  ConnectionLoaded copyWith({List<ConnectionEntity>? connections, bool? isRefreshing}) {
    return ConnectionLoaded(
      connections: connections ?? this.connections,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [connections, isRefreshing];
}

final class ConnectionConnected extends ConnectionState {
  const ConnectionConnected({required this.connection, required this.connections});

  final ConnectionEntity connection;
  final List<ConnectionEntity> connections;

  @override
  List<Object?> get props => [connection, connections];
}

final class ConnectionFailure extends ConnectionState {
  const ConnectionFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
