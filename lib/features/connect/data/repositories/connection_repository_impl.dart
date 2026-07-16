import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/connection_entity.dart';
import '../../domain/repositories/connection_repository.dart';

class ConnectionRepositoryImpl implements ConnectionRepository {
  ConnectionRepositoryImpl(this._client);

  final SupabaseClient _client;
  static const _qrPrefix = 'echo://connect/';

  @override
  String connectQrPayload(String userId) => '$_qrPrefix$userId';

  @override
  Future<List<ConnectionEntity>> getConnections() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final rows = await _client
        .from('relationships')
        .select('''
          created_at,
          first_met_at,
          profiles!relationships_other_profile_id_fkey(
            id,
            display_name,
            full_name,
            avatar_url
          )
        ''')
        .eq('owner_id', userId)
        .order('created_at', ascending: false);

    return (rows as List).map((row) => _mapConnection(row as Map<String, dynamic>)).toList();
  }

  @override
  Future<ConnectionEntity> connectWithUser(String otherProfileId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const AuthException('Not authenticated');
    if (userId == otherProfileId) {
      throw const AuthException('You cannot connect with yourself');
    }

    await _client.rpc('connect_with_user', params: {'p_other_profile_id': otherProfileId});

    final profile = await _client
        .from('profiles')
        .select('id, display_name, full_name, avatar_url')
        .eq('id', otherProfileId)
        .maybeSingle();

    if (profile == null) throw const AuthException('User not found');

    final avatar = (profile['avatar_url'] as String?)?.trim();
    return ConnectionEntity(
      profileId: profile['id'] as String,
      displayName: _resolveName(profile),
      avatarUrl: avatar != null && avatar.isNotEmpty ? avatar : null,
      connectedAt: DateTime.now().toUtc(),
    );
  }

  ConnectionEntity _mapConnection(Map<String, dynamic> row) {
    final profile = row['profiles'] as Map<String, dynamic>?;
    final avatar = (profile?['avatar_url'] as String?)?.trim();
    return ConnectionEntity(
      profileId: profile?['id'] as String? ?? '',
      displayName: _resolveName(profile ?? {}),
      avatarUrl: avatar != null && avatar.isNotEmpty ? avatar : null,
      connectedAt: DateTime.parse((row['first_met_at'] ?? row['created_at']) as String),
    );
  }

  String _resolveName(Map<String, dynamic> profile) {
    final display = (profile['display_name'] as String?)?.trim() ?? '';
    if (display.isNotEmpty) return display;
    final full = (profile['full_name'] as String?)?.trim() ?? '';
    if (full.isNotEmpty) return full;
    return 'Friend';
  }

  /// Parses QR payloads like `echo://connect/<uuid>` or raw UUID strings.
  static String? parseUserIdFromQr(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    const prefix = 'echo://connect/';
    if (trimmed.startsWith(prefix)) {
      final id = trimmed.substring(prefix.length).split('?').first.split('/').first;
      return _isUuid(id) ? id : null;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.scheme == 'echo' && uri.host == 'connect') {
      final segment = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : uri.queryParameters['u'];
      if (segment != null && _isUuid(segment)) return segment;
    }

    if (_isUuid(trimmed)) return trimmed;
    return null;
  }

  static bool _isUuid(String value) {
    final pattern = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    return pattern.hasMatch(value);
  }
}
