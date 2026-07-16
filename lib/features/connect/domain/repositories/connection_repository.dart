import '../entities/connection_entity.dart';

abstract class ConnectionRepository {
  Future<List<ConnectionEntity>> getConnections();

  Future<ConnectionEntity> connectWithUser(String otherProfileId);

  String connectQrPayload(String userId);
}
