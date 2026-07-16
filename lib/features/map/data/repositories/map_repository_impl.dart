import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/memory_pin.dart';
import '../../domain/repositories/map_repository.dart';

class MapRepositoryImpl implements MapRepository {
  MapRepositoryImpl(this._client);

  final SupabaseClient _client;

  static const _locationSelect = '''
    id,
    caption,
    mood,
    location_name,
    created_at,
    lat:ST_Y(location::geometry),
    lng:ST_X(location::geometry)
  ''';

  @override
  Future<List<MemoryPin>> getMemoryPins() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final results = await Future.wait([
      _client
          .from('memories')
          .select(_locationSelect)
          .eq('user_id', userId)
          .not('location', 'is', null),
      _client
          .from('posts')
          .select(_locationSelect)
          .eq('author_id', userId)
          .eq('status', 'active')
          .not('location', 'is', null),
    ]);

    final pins = <MemoryPin>[];
    final seen = <String>{};

    for (final rows in results) {
      for (final row in rows as List) {
        final map = row as Map<String, dynamic>;
        final id = map['id'] as String;
        if (!seen.add(id)) continue;
        pins.add(_mapPin(map));
      }
    }

    pins.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return pins;
  }

  MemoryPin _mapPin(Map<String, dynamic> row) {
    return MemoryPin(
      id: row['id'] as String,
      latitude: (row['lat'] as num).toDouble(),
      longitude: (row['lng'] as num).toDouble(),
      caption: row['caption'] as String?,
      mood: row['mood'] as String?,
      locationName: row['location_name'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}
