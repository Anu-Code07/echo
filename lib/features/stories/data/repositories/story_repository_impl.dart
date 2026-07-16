import 'dart:io';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/config/supabase_storage.dart';
import '../../domain/entities/story_entity.dart';
import '../../domain/repositories/story_repository.dart';

class StoryRepositoryImpl implements StoryRepository {
  StoryRepositoryImpl(this._client);

  final SupabaseClient _client;
  static const _uuid = Uuid();

  @override
  Future<List<StoryGroupEntity>> getActiveStoryGroups() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final friendRows = await _client.from('relationships').select('other_profile_id').eq('owner_id', userId);
    final visibleAuthors = {
      userId,
      ...(friendRows as List).map((row) => (row as Map<String, dynamic>)['other_profile_id'] as String),
    };

    final rows = await _client
        .from('stories')
        .select('''
          id,
          author_id,
          type,
          storage_path,
          caption,
          created_at,
          expires_at,
          profiles!stories_author_id_fkey(display_name, avatar_url)
        ''')
        .inFilter('author_id', visibleAuthors.toList())
        .gt('expires_at', DateTime.now().toUtc().toIso8601String())
        .order('created_at', ascending: true);

    final grouped = <String, List<StoryEntity>>{};
    final meta = <String, ({String name, String? avatar})>{};

    for (final row in rows as List) {
      final map = row as Map<String, dynamic>;
      final authorId = map['author_id'] as String;
      final profile = map['profiles'] as Map<String, dynamic>?;
      final authorName = _resolveName(profile);
      final avatarUrl = (profile?['avatar_url'] as String?)?.trim();

      meta[authorId] = (name: authorName, avatar: avatarUrl?.isNotEmpty == true ? avatarUrl : null);

      grouped.putIfAbsent(authorId, () => []);
      grouped[authorId]!.add(_mapStory(map, authorName: authorName, avatarUrl: avatarUrl));
    }

    return grouped.entries
        .map(
          (entry) => StoryGroupEntity(
            authorId: entry.key,
            authorName: meta[entry.key]!.name,
            avatarUrl: meta[entry.key]!.avatar,
            stories: entry.value,
            isOwn: entry.key == userId,
          ),
        )
        .toList()
      ..sort((a, b) {
        if (a.isOwn != b.isOwn) return a.isOwn ? -1 : 1;
        return b.stories.last.createdAt.compareTo(a.stories.last.createdAt);
      });
  }

  @override
  Future<StoryEntity> createStory({
    required String type,
    required String localPath,
    String caption = '',
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const AuthException('Not authenticated');

    await _ensureProfile(userId);

    final media = _StoryMedia.fromFile(localPath, type: type);
    final storagePath = '$userId/stories/${_uuid.v4()}.${media.extension}';

    await _client.storage.from(SupabaseStorage.echoPostsBucket).uploadBinary(
          storagePath,
          media.bytes,
          fileOptions: FileOptions(contentType: media.mime, upsert: false),
        );

    final row = await _client
        .from('stories')
        .insert({
          'author_id': userId,
          'type': type,
          'storage_path': storagePath,
          'media_type': media.mime,
          'caption': caption,
        })
        .select('''
          id,
          author_id,
          type,
          storage_path,
          caption,
          created_at,
          expires_at,
          profiles!stories_author_id_fkey(display_name, avatar_url)
        ''')
        .single();

    final profile = row['profiles'] as Map<String, dynamic>?;
    final avatarUrl = (profile?['avatar_url'] as String?)?.trim();
    return _mapStory(row, authorName: _resolveName(profile), avatarUrl: avatarUrl);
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

  StoryEntity _mapStory(
    Map<String, dynamic> row, {
    required String authorName,
    String? avatarUrl,
  }) {
    final storagePath = row['storage_path'] as String;
    return StoryEntity(
      id: row['id'] as String,
      authorId: row['author_id'] as String,
      authorName: authorName,
      avatarUrl: avatarUrl,
      type: row['type'] as String,
      mediaUrl: SupabaseStorage.publicUrl(_client, storagePath),
      caption: (row['caption'] as String?) ?? '',
      createdAt: DateTime.parse(row['created_at'] as String),
      expiresAt: DateTime.parse(row['expires_at'] as String),
    );
  }

  String _resolveName(Map<String, dynamic>? profile) {
    if (profile == null) return 'Someone';
    final display = (profile['display_name'] as String?)?.trim() ?? '';
    if (display.isNotEmpty) return display;
    return 'Someone';
  }
}

class _StoryMedia {
  _StoryMedia({required this.bytes, required this.mime, required this.extension});

  factory _StoryMedia.fromFile(String path, {required String type}) {
    final file = File(path);
    if (!file.existsSync()) {
      throw const StorageException('Could not read the media file. Try again.');
    }
    final lower = path.toLowerCase();
    final mime = type == 'voice'
        ? 'audio/mp4'
        : type == 'video'
            ? (lower.endsWith('.mov') ? 'video/quicktime' : 'video/mp4')
            : lower.endsWith('.png')
                ? 'image/png'
                : lower.endsWith('.webp')
                    ? 'image/webp'
                    : lower.endsWith('.heic')
                        ? 'image/heic'
                        : lower.endsWith('.heif')
                            ? 'image/heif'
                            : 'image/jpeg';
    final ext = type == 'voice'
        ? 'm4a'
        : type == 'video'
            ? (lower.endsWith('.mov') ? 'mov' : 'mp4')
            : lower.endsWith('.png')
                ? 'png'
                : lower.endsWith('.webp')
                    ? 'webp'
                    : lower.endsWith('.heic')
                        ? 'heic'
                        : lower.endsWith('.heif')
                            ? 'heif'
                            : 'jpg';
    return _StoryMedia(bytes: file.readAsBytesSync(), mime: mime, extension: ext);
  }

  final Uint8List bytes;
  final String mime;
  final String extension;
}
