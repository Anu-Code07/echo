import 'dart:io';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_storage.dart';
import '../../../auth/domain/entities/user_profile.dart';

abstract class ProfileRepository {
  Future<UserProfile?> getCurrentProfile();
  Future<UserProfile> updateAvatar({required String localPath});
  Future<UserProfile> removeAvatar();
  Future<UserProfile> updateDisplayName(String displayName);
}

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<UserProfile?> getCurrentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    var data = await _client
        .from('profiles')
        .select('id, display_name, full_name, bio, avatar_url, memory_count, cities_visited, countries_visited')
        .eq('id', user.id)
        .maybeSingle();

    if (data == null) {
      await _ensureProfileFromAuth(user);
      data = await _client
          .from('profiles')
          .select('id, display_name, full_name, bio, avatar_url, memory_count, cities_visited, countries_visited')
          .eq('id', user.id)
          .maybeSingle();
    } else {
      data = await _syncGoogleNameIfNeeded(user, data);
    }

    if (data == null) {
      return UserProfile(id: user.id, displayName: _nameFromAuth(user) ?? user.email?.split('@').first ?? 'You');
    }

    return _mapProfile(data);
  }

  @override
  Future<UserProfile> updateDisplayName(String displayName) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const AuthException('Not authenticated');

    final trimmed = displayName.trim();
    if (trimmed.isEmpty) {
      throw const AuthException('Display name cannot be empty');
    }
    if (trimmed.length > 40) {
      throw const AuthException('Display name must be 40 characters or less');
    }

    final data = await _client
        .from('profiles')
        .update({'display_name': trimmed})
        .eq('id', userId)
        .select('id, display_name, full_name, bio, avatar_url, memory_count, cities_visited, countries_visited')
        .single();

    return _mapProfile(data);
  }

  Future<void> _ensureProfileFromAuth(User user) async {
    final name = _nameFromAuth(user) ?? user.email?.split('@').first ?? 'You';
    final meta = user.userMetadata ?? {};
    final avatar = (meta['avatar_url'] as String?) ?? (meta['picture'] as String?);

    await _client.from('profiles').upsert({
      'id': user.id,
      'email': user.email ?? '',
      'display_name': name,
      'full_name': (meta['full_name'] as String?) ?? (meta['name'] as String?) ?? name,
      if (avatar != null && avatar.toString().trim().isNotEmpty) 'avatar_url': avatar.toString().trim(),
    });
  }

  Future<Map<String, dynamic>> _syncGoogleNameIfNeeded(User user, Map<String, dynamic> data) async {
    final display = (data['display_name'] as String?)?.trim() ?? '';
    if (display.isNotEmpty && display != 'You') return data;

    final googleName = _nameFromAuth(user);
    if (googleName == null || googleName.isEmpty) return data;

    final meta = user.userMetadata ?? {};
    final updated = await _client
        .from('profiles')
        .update({
          'display_name': googleName,
          'full_name': (data['full_name'] as String?)?.trim().isNotEmpty == true
              ? data['full_name']
              : (meta['full_name'] as String?) ?? (meta['name'] as String?) ?? googleName,
        })
        .eq('id', user.id)
        .select('id, display_name, full_name, bio, avatar_url, memory_count, cities_visited, countries_visited')
        .single();

    return updated;
  }

  String? _nameFromAuth(User user) {
    final meta = user.userMetadata ?? {};
    for (final key in ['full_name', 'name', 'display_name']) {
      final value = (meta[key] as String?)?.trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  @override
  Future<UserProfile> updateAvatar({required String localPath}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const AuthException('Not authenticated');

    final media = _AvatarMedia.fromFile(localPath);
    final storagePath = '$userId/avatar.${media.extension}';

    await _client.storage.from(SupabaseStorage.echoPostsBucket).uploadBinary(
          storagePath,
          media.bytes,
          fileOptions: FileOptions(contentType: media.mime, upsert: true),
        );

    final avatarUrl = SupabaseStorage.publicUrl(_client, storagePath);

    final data = await _client
        .from('profiles')
        .update({'avatar_url': avatarUrl})
        .eq('id', userId)
        .select('id, display_name, full_name, bio, avatar_url, memory_count, cities_visited, countries_visited')
        .single();

    return _mapProfile(data);
  }

  @override
  Future<UserProfile> removeAvatar() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const AuthException('Not authenticated');

    final data = await _client
        .from('profiles')
        .update({'avatar_url': null})
        .eq('id', userId)
        .select('id, display_name, full_name, bio, avatar_url, memory_count, cities_visited, countries_visited')
        .single();

    return _mapProfile(data);
  }

  UserProfile _mapProfile(Map<String, dynamic> data) {
    final avatar = (data['avatar_url'] as String?)?.trim();
    return UserProfile(
      id: data['id'] as String,
      displayName: _resolveDisplayName(data),
      bio: (data['bio'] as String?) ?? '',
      avatarUrl: avatar != null && avatar.isNotEmpty ? avatar : null,
      memoryCount: (data['memory_count'] as int?) ?? 0,
      citiesVisited: (data['cities_visited'] as int?) ?? 0,
      countriesVisited: (data['countries_visited'] as int?) ?? 0,
    );
  }

  String _resolveDisplayName(Map<String, dynamic> data) {
    final display = (data['display_name'] as String?)?.trim() ?? '';
    if (display.isNotEmpty) return display;
    final full = (data['full_name'] as String?)?.trim() ?? '';
    if (full.isNotEmpty) return full;
    return 'You';
  }
}

class _AvatarMedia {
  _AvatarMedia({required this.bytes, required this.mime, required this.extension});

  factory _AvatarMedia.fromFile(String path) {
    final file = File(path);
    if (!file.existsSync()) {
      throw const StorageException('Could not read the photo. Try picking again.');
    }
    final lower = path.toLowerCase();
    final mime = lower.endsWith('.png')
        ? 'image/png'
        : lower.endsWith('.webp')
            ? 'image/webp'
            : 'image/jpeg';
    final ext = lower.endsWith('.png')
        ? 'png'
        : lower.endsWith('.webp')
            ? 'webp'
            : 'jpg';
    return _AvatarMedia(bytes: file.readAsBytesSync(), mime: mime, extension: ext);
  }

  final Uint8List bytes;
  final String mime;
  final String extension;
}
