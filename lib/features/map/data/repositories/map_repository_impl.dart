import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/memory_pin.dart';
import '../../domain/repositories/map_repository.dart';

class MapRepositoryImpl implements MapRepository {
  MapRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<List<MemoryPin>> getMemoryPins() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final rows = await _client
        .from('memories')
        .select('''
          id,
          caption,
          mood,
          location_name,
          created_at,
          lat:ST_Y(location::geometry),
          lng:ST_X(location::geometry)
        ''')
        .eq('user_id', userId)
        .not('location', 'is', null);

    return (rows as List)
        .map(
          (row) => MemoryPin(
            id: row['id'] as String,
            latitude: (row['lat'] as num).toDouble(),
            longitude: (row['lng'] as num).toDouble(),
            caption: row['caption'] as String?,
            mood: row['mood'] as String?,
            locationName: row['location_name'] as String?,
            createdAt: DateTime.parse(row['created_at'] as String),
          ),
        )
        .toList();
  }
}
