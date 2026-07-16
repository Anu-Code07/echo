import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/ai_content_entity.dart';
import '../../domain/repositories/ai_repository.dart';

class AiRepositoryImpl implements AiRepository {
  AiRepositoryImpl(this._client);

  final SupabaseClient _client;

  static const _templates = {
    'journal': (
      title: 'Today\'s journal',
      body: 'Today you explored your city, captured new memories, and Echo turned them into chapters. '
          'You walked through familiar streets, met friends, and finished the evening with quiet reflection. '
          'Tomorrow, Echo will keep writing your story.',
    ),
    'wrapped': (
      title: 'Your month in Echo',
      body: 'Top city: Goa · Favorite mood: joyful · Memories captured: growing every week. '
          'You visited 3 new places, shared moments with close friends, and your happiest day was last Saturday. '
          'Like Spotify Wrapped — but for your life.',
    ),
    'movie': (
      title: 'Weekly memory movie',
      body: 'Scene 1: Morning light on your feed.\nScene 2: Laughter with friends.\nScene 3: Sunset at the beach.\n'
          'Scene 4: Late-night voice note.\n\nEcho stitched your week into a cinematic recap with music and transitions.',
    ),
  };

  @override
  Future<AiContentEntity> getOrGenerate(String jobType) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const AuthException('Not authenticated');

    final existing = await _client
        .from('ai_jobs')
        .select()
        .eq('user_id', userId)
        .eq('job_type', jobType)
        .eq('status', 'completed')
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (existing != null) return _map(existing);

    final template = _templates[jobType] ?? (title: 'Echo AI', body: 'Your historian is preparing this chapter.');
    final row = await _client
        .from('ai_jobs')
        .insert({
          'user_id': userId,
          'job_type': jobType,
          'status': 'completed',
          'output': {'title': template.title, 'body': template.body},
        })
        .select()
        .single();

    return _map(row);
  }

  @override
  Future<List<AiContentEntity>> listByType(String jobType) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final rows = await _client
        .from('ai_jobs')
        .select()
        .eq('user_id', userId)
        .eq('job_type', jobType)
        .order('created_at', ascending: false)
        .limit(10);

    return (rows as List).map((r) => _map(r as Map<String, dynamic>)).toList();
  }

  AiContentEntity _map(Map<String, dynamic> row) {
    final output = row['output'] as Map<String, dynamic>? ?? {};
    return AiContentEntity(
      id: row['id'] as String,
      jobType: row['job_type'] as String,
      title: (output['title'] as String?) ?? 'Echo AI',
      body: (output['body'] as String?) ?? '',
      status: row['status'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}
