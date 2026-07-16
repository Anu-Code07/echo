import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/circle_entity.dart';
import '../../domain/repositories/circle_repository.dart';

class CircleRepositoryImpl implements CircleRepository {
  CircleRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<List<CircleEntity>> getCircles() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final rows = await _client
        .from('circles')
        .select('id, owner_id, name, slug, color_hex, created_at')
        .eq('owner_id', userId)
        .order('created_at');

    return (rows as List)
        .map(
          (row) => CircleEntity(
            id: row['id'] as String,
            ownerId: row['owner_id'] as String,
            name: row['name'] as String,
            slug: row['slug'] as String,
            colorHex: row['color_hex'] as String?,
            createdAt: DateTime.parse(row['created_at'] as String),
          ),
        )
        .toList();
  }
}
