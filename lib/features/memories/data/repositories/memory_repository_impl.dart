import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_storage.dart';
import '../../domain/entities/album_entity.dart';
import '../../domain/entities/memory_entity.dart';
import '../../domain/repositories/memory_repository.dart';

class MemoryRepositoryImpl implements MemoryRepository {
  MemoryRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<List<MemoryEntity>> getMemories() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final rows = await _client
        .from('memories')
        .select('''
          id,
          user_id,
          source_post_id,
          album_id,
          type,
          caption,
          mood,
          location_name,
          ai_tags,
          is_private,
          created_at,
          memory_media(storage_path, sort_order)
        ''')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((row) => _mapMemory(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<AlbumEntity>> getAlbums() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final rows = await _client
        .from('albums')
        .select('''
          id,
          user_id,
          title,
          cover_storage_path,
          narrative,
          memory_count,
          start_date,
          end_date,
          event_type,
          ai_generated,
          created_at
        ''')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (rows as List)
        .map(
          (row) => AlbumEntity(
            id: row['id'] as String,
            userId: row['user_id'] as String,
            title: row['title'] as String,
            coverUrl: row['cover_storage_path'] != null
                ? SupabaseStorage.publicUrl(_client, row['cover_storage_path'] as String)
                : null,
            narrative: row['narrative'] as String?,
            memoryCount: (row['memory_count'] as int?) ?? 0,
            startDate: row['start_date'] != null ? DateTime.parse(row['start_date'] as String) : null,
            endDate: row['end_date'] != null ? DateTime.parse(row['end_date'] as String) : null,
            eventType: row['event_type'] as String?,
            aiGenerated: (row['ai_generated'] as bool?) ?? true,
            createdAt: DateTime.parse(row['created_at'] as String),
          ),
        )
        .toList();
  }

  MemoryEntity _mapMemory(Map<String, dynamic> row) {
    final mediaPath = _firstMedia(row['memory_media']);
    return MemoryEntity(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      sourcePostId: row['source_post_id'] as String?,
      albumId: row['album_id'] as String?,
      type: row['type'] as String,
      caption: (row['caption'] as String?) ?? '',
      mood: row['mood'] as String?,
      locationName: row['location_name'] as String?,
      mediaUrl: mediaPath != null ? SupabaseStorage.publicUrl(_client, mediaPath) : null,
      aiTags: ((row['ai_tags'] as List?) ?? const []).cast<String>(),
      isPrivate: (row['is_private'] as bool?) ?? false,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  String? _firstMedia(dynamic mediaRows) {
    if (mediaRows is! List || mediaRows.isEmpty) return null;
    final sorted = mediaRows.cast<Map<String, dynamic>>().toList()
      ..sort((a, b) => ((a['sort_order'] as int?) ?? 0).compareTo((b['sort_order'] as int?) ?? 0));
    return sorted.first['storage_path'] as String?;
  }
}
