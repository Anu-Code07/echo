import 'package:intl/intl.dart';

import '../../../feed/domain/entities/post_entity.dart';
import '../entities/daily_journal_entity.dart';

class ComputeDailyJournalUseCase {
  const ComputeDailyJournalUseCase();

  DailyJournalEntity call(List<PostEntity> posts) {
    final today = _todayPosts(posts);
    if (today.isEmpty) {
      return const DailyJournalEntity(
        momentCount: 0,
        introLine: 'Your journal is waiting for today\'s first moment.',
        highlights: [],
        closingLine: 'Capture something — even a small one counts.',
      );
    }

    final sorted = [...today]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final count = sorted.length;
    final topPlace = _topPlace(sorted);
    final mood = _topMood(sorted);
    final highlights = sorted.map(_highlight).toList();

    return DailyJournalEntity(
      momentCount: count,
      introLine: count == 1 ? 'You captured 1 moment today.' : 'You captured $count moments today.',
      topPlace: topPlace,
      mood: mood,
      highlights: highlights,
      closingLine: _closingLine(count, mood),
    );
  }

  List<PostEntity> _todayPosts(List<PostEntity> posts) {
    final now = DateTime.now();
    return posts.where((post) {
      final local = post.createdAt.toLocal();
      return local.year == now.year && local.month == now.month && local.day == now.day;
    }).toList();
  }

  String? _topPlace(List<PostEntity> posts) {
    final counts = <String, int>{};
    for (final post in posts) {
      final name = post.locationName?.trim();
      if (name == null || name.isEmpty) continue;
      counts[name] = (counts[name] ?? 0) + 1;
    }
    if (counts.isEmpty) return null;
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  String? _topMood(List<PostEntity> posts) {
    final counts = <String, int>{};
    for (final post in posts) {
      final mood = post.mood?.trim();
      if (mood == null || mood.isEmpty) continue;
      counts[mood] = (counts[mood] ?? 0) + 1;
    }
    if (counts.isEmpty) return null;
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  DailyJournalHighlightEntity _highlight(PostEntity post) {
    final time = DateFormat('h a').format(post.createdAt.toLocal()).toLowerCase();
    final label = switch (post.type) {
      'photo' => 'Photo at $time',
      'video' => 'Video at $time',
      'voice' => 'Voice note at $time',
      'text' => 'Note at $time',
      _ => 'Moment at $time',
    };

    return DailyJournalHighlightEntity(
      label: label,
      createdAt: post.createdAt,
      mediaUrl: post.mediaUrl,
      mood: post.mood,
      locationName: post.locationName,
    );
  }

  String _closingLine(int count, String? mood) {
    if (count >= 3) {
      return mood != null ? 'A full day — mostly feeling $mood.' : 'A full day — keep the streak alive.';
    }
    if (count == 2) {
      return 'Two beats in your day so far.';
    }
    return mood != null ? 'One moment, feeling $mood.' : 'One moment — the day is still young.';
  }
}
