import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._client, this._local);

  final SupabaseClient _client;
  final FlutterLocalNotificationsPlugin _local;

  @override
  Future<List<NotificationEntity>> getNotifications() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final rows = await _client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(30);

    return (rows as List).map((row) {
      final map = row as Map<String, dynamic>;
      final payload = map['payload'] as Map<String, dynamic>? ?? {};
      final type = map['type'] as String;
      return NotificationEntity(
        id: map['id'] as String,
        type: type,
        title: _titleFor(type),
        body: (payload['body'] as String?) ?? _bodyFor(type, payload),
        createdAt: DateTime.parse(map['created_at'] as String),
        isRead: map['read_at'] != null,
      );
    }).toList();
  }

  @override
  Future<void> markRead(String id) async {
    await _client.from('notifications').update({
      'read_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', id);
  }

  @override
  Future<void> showLocalNotification({required String title, required String body}) async {
    const android = AndroidNotificationDetails('echo', 'Echo', importance: Importance.high, priority: Priority.high);
    const ios = DarwinNotificationDetails();
    await _local.show(0, title, body, const NotificationDetails(android: android, iOS: ios));
  }

  String _titleFor(String type) => switch (type) {
        'commented' => 'New comment',
        'ai_story_ready' => 'Weekly story ready',
        'ai_movie_ready' => 'Memory movie ready',
        'memory_reminder' => 'Memory reminder',
        _ => 'Echo',
      };

  String _bodyFor(String type, Map<String, dynamic> payload) => switch (type) {
        'commented' => 'Someone commented on your post',
        'ai_story_ready' => 'Your AI journal is ready to read',
        'ai_movie_ready' => 'Your weekly recap movie is ready',
        _ => payload.toString(),
      };
}
