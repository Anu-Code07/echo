part of 'connection_bloc.dart';

sealed class ConnectionEvent extends Equatable {
  const ConnectionEvent();

  @override
  List<Object?> get props => [];
}

final class ConnectionLoadRequested extends ConnectionEvent {
  const ConnectionLoadRequested();
}

final class ConnectionQrConnectRequested extends ConnectionEvent {
  const ConnectionQrConnectRequested(this.qrPayload);

  final String qrPayload;

  @override
  List<Object?> get props => [qrPayload];
}
