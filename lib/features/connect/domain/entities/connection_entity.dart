import 'package:equatable/equatable.dart';

class ConnectionEntity extends Equatable {
  const ConnectionEntity({
    required this.profileId,
    required this.displayName,
    this.avatarUrl,
    required this.connectedAt,
  });

  final String profileId;
  final String displayName;
  final String? avatarUrl;
  final DateTime connectedAt;

  @override
  List<Object?> get props => [profileId, displayName, avatarUrl, connectedAt];
}
