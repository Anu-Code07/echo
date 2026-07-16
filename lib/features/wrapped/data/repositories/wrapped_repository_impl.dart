import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_storage.dart';
import '../../domain/entities/wrapped_moment_entity.dart';
import '../../domain/repositories/wrapped_repository.dart';

class WrappedRepositoryImpl implements WrappedRepository {
  WrappedRepositoryImpl(this._client);

  final SupabaseClient _client;

  static const _memorySelect = '''
    id,
    type,
    caption,
    mood,
    location_name,
    created_at,
    lat:ST_Y(location::geometry),
    lng:ST_X(location::geometry),
    memory_media(storage_path, sort_order)
  ''';

  static const _postSelect = '''
    id,
    type,
    caption,
    mood,
    location_name,
    created_at,
    lat:ST_Y(location::geometry),
    lng:ST_X(location::geometry),
    post_media(storage_path, sort_order),
    reactions(author_id, emoji)
  ''';

  @override
  Future<List<WrappedMomentEntity>> getMoments({
    required WrappedPeriod period,
    DateTime? referenceDate,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final now = referenceDate ?? DateTime.now();
    final range = _rangeFor(period, now);

    final results = await Future.wait([
      _client
          .from('memories')
          .select(_memorySelect)
          .eq('user_id', userId)
          .gte('created_at', range.start.toUtc().toIso8601String())
          .lte('created_at', range.end.toUtc().toIso8601String()),
      _client
          .from('posts')
          .select(_postSelect)
          .eq('author_id', userId)
          .gte('created_at', range.start.toUtc().toIso8601String())
          .lte('created_at', range.end.toUtc().toIso8601String()),
    ]);

    final moments = <WrappedMomentEntity>[];
    final seen = <String>{};

    for (final row in results[0] as List) {
      final map = row as Map<String, dynamic>;
      final id = map['id'] as String;
      if (!seen.add('memory:$id')) continue;
      moments.add(_mapMemory(map));
    }

    for (final row in results[1] as List) {
      final map = row as Map<String, dynamic>;
      final id = map['id'] as String;
      if (!seen.add('post:$id')) continue;
      moments.add(_mapPost(map));
    }

    moments.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return moments;
  }

  ({DateTime start, DateTime end}) _rangeFor(WrappedPeriod period, DateTime now) {
    if (period == WrappedPeriod.weekly) {
      final weekday = now.weekday;
      final start = DateTime(now.year, now.month, now.day).subtract(Duration(days: weekday - 1));
      final end = start.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
      return (start: start, end: end);
    }

    final start = DateTime(now.year, now.month);
    final end = DateTime(now.year, now.month + 1).subtract(const Duration(seconds: 1));
    return (start: start, end: end);
  }

  WrappedMomentEntity _mapMemory(Map<String, dynamic> row) {
    final mediaPath = _firstMedia(row['memory_media']);
    final lat = row['lat'];
    final lng = row['lng'];

    return WrappedMomentEntity(
      id: row['id'] as String,
      type: row['type'] as String,
      caption: (row['caption'] as String?) ?? '',
      mood: row['mood'] as String?,
      locationName: row['location_name'] as String?,
      mediaUrl: mediaPath != null ? SupabaseStorage.publicUrl(_client, mediaPath) : null,
      createdAt: DateTime.parse(row['created_at'] as String),
      latitude: lat is num ? lat.toDouble() : null,
      longitude: lng is num ? lng.toDouble() : null,
    );
  }

  WrappedMomentEntity _mapPost(Map<String, dynamic> row) {
    final mediaPath = _firstMedia(row['post_media']);
    final reactions = (row['reactions'] as List?) ?? const [];
    final lat = row['lat'];
    final lng = row['lng'];

    return WrappedMomentEntity(
      id: row['id'] as String,
      type: row['type'] as String,
      caption: (row['caption'] as String?) ?? '',
      mood: row['mood'] as String?,
      locationName: row['location_name'] as String?,
      mediaUrl: mediaPath != null ? SupabaseStorage.publicUrl(_client, mediaPath) : null,
      createdAt: DateTime.parse(row['created_at'] as String),
      reactionCount: reactions.length,
      latitude: lat is num ? lat.toDouble() : null,
      longitude: lng is num ? lng.toDouble() : null,
    );
  }

  String? _firstMedia(dynamic mediaRows) {
    if (mediaRows is! List || mediaRows.isEmpty) return null;
    final sorted = mediaRows.cast<Map<String, dynamic>>().toList()
      ..sort((a, b) => ((a['sort_order'] as int?) ?? 0).compareTo((b['sort_order'] as int?) ?? 0));
    return sorted.first['storage_path'] as String?;
  }
}
