import 'dart:io';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/config/supabase_storage.dart';
import '../../domain/entities/post_entity.dart';
import '../../domain/entities/post_reaction_entity.dart';
import '../../domain/repositories/post_repository.dart';

class PostRepositoryImpl implements PostRepository {
  PostRepositoryImpl(this._client);

  final SupabaseClient _client;
  static const _uuid = Uuid();

  @override
  Future<List<PostEntity>> getMyActivePosts() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final rows = await _client
        .from('posts')
        .select(_postSelect)
        .eq('status', 'active')
        .eq('author_id', userId)
        .gt('expires_at', DateTime.now().toUtc().toIso8601String())
        .order('created_at', ascending: false);

    return _mapPosts(rows);
  }

  @override
  Future<List<PostEntity>> getFriendsActivePosts() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final friendRows = await _client.from('relationships').select('other_profile_id').eq('owner_id', userId);
    final friendIds = (friendRows as List)
        .map((row) => (row as Map<String, dynamic>)['other_profile_id'] as String)
        .toList();
    if (friendIds.isEmpty) return [];

    final rows = await _client
        .from('posts')
        .select(_postSelect)
        .eq('status', 'active')
        .inFilter('author_id', friendIds)
        .gt('expires_at', DateTime.now().toUtc().toIso8601String())
        .order('created_at', ascending: false);

    return _mapPosts(rows);
  }

  static const _postSelect = '''
          id,
          author_id,
          caption,
          mood,
          location_name,
          type,
          created_at,
          expires_at,
          profiles!posts_author_id_fkey(display_name),
          post_media(storage_path, sort_order),
          reactions(author_id, emoji)
        ''';

  List<PostEntity> _mapPosts(dynamic rows) {
    return (rows as List)
        .map((row) => _mapPost(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<PostEntity>> getActivePosts() => getMyActivePosts();

  @override
  Future<PostEntity> createPost({
    required String caption,
    required String type,
    String? mood,
    String? locationName,
    double? latitude,
    double? longitude,
    List<String>? circleIds,
    List<int>? imageBytes,
    String? imagePath,
    String? videoPath,
    String? voicePath,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const AuthException('Not authenticated');

    await _ensureProfile(userId);

    final media = _resolveMedia(
      imageBytes: imageBytes,
      imagePath: imagePath,
      videoPath: videoPath,
      voicePath: voicePath,
    );

    String? storagePath;
    if (media != null) {
      storagePath = '$userId/${_uuid.v4()}.${media.extension}';
      await _client.storage.from(SupabaseStorage.echoPostsBucket).uploadBinary(
            storagePath,
            media.bytes,
            fileOptions: FileOptions(contentType: media.mime, upsert: false),
          );
    }

    final postRow = await _client
        .from('posts')
        .insert({
          'author_id': userId,
          'type': type,
          'status': 'active',
          'caption': caption,
          if (mood != null) 'mood': mood,
          if (locationName != null) 'location_name': locationName,
          if (latitude != null && longitude != null)
            'location': 'SRID=4326;POINT($longitude $latitude)',
        })
        .select('''
          id,
          author_id,
          caption,
          mood,
          location_name,
          type,
          created_at,
          expires_at,
          profiles!posts_author_id_fkey(display_name),
          post_media(storage_path, sort_order),
          reactions(author_id, emoji)
        ''')
        .single();

    final postId = postRow['id'] as String;

    if (storagePath != null && media != null) {
      await _client.from('post_media').insert({
        'post_id': postId,
        'storage_path': storagePath,
        'media_type': media.mime,
        'sort_order': 0,
      });
      postRow['post_media'] = [{'storage_path': storagePath, 'sort_order': 0}];
    }

    if (circleIds != null && circleIds.isNotEmpty) {
      await _client.from('post_circles').insert(
            circleIds.map((circleId) => {'post_id': postId, 'circle_id': circleId}).toList(),
          );
    }

    return _mapPost(postRow);
  }

  Future<void> _ensureProfile(String userId) async {
    final existing = await _client.from('profiles').select('id').eq('id', userId).maybeSingle();
    if (existing != null) return;

    final user = _client.auth.currentUser;
    final email = user?.email ?? '';
    final meta = user?.userMetadata ?? {};
    final name = (meta['full_name'] as String?) ??
        (meta['name'] as String?) ??
        (meta['display_name'] as String?) ??
        email.split('@').first;

    await _client.from('profiles').insert({
      'id': userId,
      'email': email,
      'display_name': name.isNotEmpty ? name : 'You',
      'full_name': name,
    });
  }

  _MediaPayload? _resolveMedia({
    List<int>? imageBytes,
    String? imagePath,
    String? videoPath,
    String? voicePath,
  }) {
    if (imageBytes != null) {
      return _MediaPayload(bytes: Uint8List.fromList(imageBytes), mime: 'image/jpeg', extension: 'jpg');
    }
    if (imagePath != null) {
      return _MediaPayload.fromFile(imagePath, fallbackMime: 'image/jpeg', fallbackExt: 'jpg');
    }
    if (videoPath != null) {
      return _MediaPayload.fromFile(videoPath, fallbackMime: 'video/mp4', fallbackExt: 'mp4');
    }
    if (voicePath != null) {
      return _MediaPayload.fromFile(voicePath, fallbackMime: 'audio/mp4', fallbackExt: 'm4a');
    }
    return null;
  }

  @override
  Future<void> addReaction({required String postId, required String emoji}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const AuthException('Not authenticated');

    final existing = await _client
        .from('reactions')
        .select('id')
        .eq('post_id', postId)
        .eq('author_id', userId)
        .eq('emoji', emoji)
        .maybeSingle();

    if (existing != null) {
      await _client.from('reactions').delete().eq('id', existing['id'] as String);
      return;
    }

    await _client.from('reactions').insert({
      'post_id': postId,
      'author_id': userId,
      'emoji': emoji,
    });
  }

  @override
  Future<int> archiveExpired() async {
    final count = await _client.rpc('archive_expired_posts');
    return count as int? ?? 0;
  }

  PostEntity _mapPost(Map<String, dynamic> row) {
    final profile = row['profiles'] as Map<String, dynamic>?;
    final authorId = row['author_id'] as String;
    final authorName = _resolveName(profile);
    final media = _firstMedia(row['post_media']);
    final mediaUrl = media != null ? SupabaseStorage.publicUrl(_client, media) : null;
    final reactions = _mapReactions(row['reactions']);

    return PostEntity(
      id: row['id'] as String,
      authorId: authorId,
      authorName: authorName,
      caption: (row['caption'] as String?) ?? '',
      mood: row['mood'] as String?,
      locationName: row['location_name'] as String?,
      type: row['type'] as String,
      mediaUrl: mediaUrl,
      createdAt: DateTime.parse(row['created_at'] as String),
      expiresAt: DateTime.parse(row['expires_at'] as String),
      reactions: reactions,
    );
  }

  String _resolveName(Map<String, dynamic>? profile) {
    if (profile == null) return 'Someone';
    final display = (profile['display_name'] as String?)?.trim() ?? '';
    if (display.isNotEmpty) return display;
    return 'Someone';
  }

  String? _firstMedia(dynamic mediaRows) {
    if (mediaRows is! List || mediaRows.isEmpty) return null;
    final sorted = mediaRows.cast<Map<String, dynamic>>().toList()
      ..sort((a, b) => ((a['sort_order'] as int?) ?? 0).compareTo((b['sort_order'] as int?) ?? 0));
    return sorted.first['storage_path'] as String?;
  }

  List<PostReactionEntity> _mapReactions(dynamic reactionRows) {
    if (reactionRows is! List) return const [];
    return reactionRows
        .map(
          (row) => PostReactionEntity(
            authorId: (row as Map<String, dynamic>)['author_id'] as String,
            emoji: row['emoji'] as String,
          ),
        )
        .toList();
  }
}

class _MediaPayload {
  _MediaPayload({required this.bytes, required this.mime, required this.extension});

  factory _MediaPayload.fromFile(String path, {required String fallbackMime, required String fallbackExt}) {
    final file = File(path);
    if (!file.existsSync()) {
      throw const StorageException('Could not read the photo or video file. Try capturing again.');
    }
    final lower = path.toLowerCase();
    final mime = lower.endsWith('.png')
        ? 'image/png'
        : lower.endsWith('.webp')
            ? 'image/webp'
            : lower.endsWith('.heic')
                ? 'image/heic'
                : lower.endsWith('.heif')
                    ? 'image/heif'
                    : lower.endsWith('.mov')
                        ? 'video/quicktime'
                        : lower.endsWith('.mp4')
                            ? 'video/mp4'
                            : lower.endsWith('.m4a') || lower.endsWith('.aac')
                                ? 'audio/mp4'
                                : fallbackMime;
    final ext = lower.endsWith('.png')
        ? 'png'
        : lower.endsWith('.webp')
            ? 'webp'
            : lower.endsWith('.heic')
                ? 'heic'
                : lower.endsWith('.heif')
                    ? 'heif'
                    : lower.endsWith('.mov')
                        ? 'mov'
                        : lower.endsWith('.mp4')
                            ? 'mp4'
                            : lower.endsWith('.m4a')
                                ? 'm4a'
                                : fallbackExt;
    return _MediaPayload(bytes: file.readAsBytesSync(), mime: mime, extension: ext);
  }

  final Uint8List bytes;
  final String mime;
  final String extension;
}
