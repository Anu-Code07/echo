import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/comment_entity.dart';
import '../../domain/repositories/comment_repository.dart';

class CommentRepositoryImpl implements CommentRepository {
  CommentRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<List<CommentEntity>> getComments(String postId) async {
    final rows = await _client
        .from('comments')
        .select('id, post_id, author_id, body, created_at, profiles!comments_author_id_fkey(display_name)')
        .eq('post_id', postId)
        .order('created_at', ascending: true);

    return (rows as List).map((row) {
      final map = row as Map<String, dynamic>;
      final profile = map['profiles'] as Map<String, dynamic>?;
      return CommentEntity(
        id: map['id'] as String,
        postId: map['post_id'] as String,
        authorId: map['author_id'] as String,
        authorName: _name(profile),
        body: map['body'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
    }).toList();
  }

  @override
  Future<void> addComment({required String postId, required String body}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const AuthException('Not authenticated');

    await _client.from('comments').insert({
      'post_id': postId,
      'author_id': userId,
      'body': body.trim(),
    });

    await _client.rpc('notify_post_author', params: {
      'p_post_id': postId,
      'p_type': 'commented',
      'p_payload': {'post_id': postId, 'body': body.trim()},
    });
  }

  String _name(Map<String, dynamic>? profile) {
    if (profile == null) return 'Someone';
    final d = (profile['display_name'] as String?)?.trim() ?? '';
    if (d.isNotEmpty) return d;
    return 'Someone';
  }
}
