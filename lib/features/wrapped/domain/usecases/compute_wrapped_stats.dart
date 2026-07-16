import 'dart:math' as math;

import 'package:intl/intl.dart';

import '../entities/wrapped_moment_entity.dart';
import '../entities/wrapped_stats_entity.dart';
import '../repositories/wrapped_repository.dart';

class ComputeWrappedStatsUseCase {
  const ComputeWrappedStatsUseCase();

  WrappedStatsEntity call({
    required WrappedPeriod period,
    required List<WrappedMomentEntity> moments,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) {
    if (moments.isEmpty) {
      return WrappedStatsEntity(
        periodLabel: _periodLabel(period, rangeStart),
        subtitle: 'Capture your first moment to start your recap.',
        totalMoments: 0,
        photoCount: 0,
        videoCount: 0,
        voiceCount: 0,
        textCount: 0,
        longestStreakDays: 0,
        totalReactions: 0,
        highlights: const [],
        albumSuggestions: const [],
      );
    }

    final sorted = [...moments]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final typeCounts = _countByType(sorted);
    final topLocation = _topLocation(sorted);
    final weekday = _mostActiveWeekday(sorted);
    final hour = _mostActiveHour(sorted);
    final streak = _longestStreak(sorted);
    final mood = _topMood(sorted);
    final happiest = _happiestDay(sorted);
    final reactions = sorted.fold<int>(0, (sum, m) => sum + m.reactionCount);
    final distance = _distanceKm(sorted);
    final highlights = _highlights(sorted);
    final albums = _albumSuggestions(sorted);

    return WrappedStatsEntity(
      periodLabel: _periodLabel(period, rangeStart),
      subtitle: _subtitle(period, sorted.length, streak),
      totalMoments: sorted.length,
      photoCount: typeCounts['photo'] ?? 0,
      videoCount: typeCounts['video'] ?? 0,
      voiceCount: typeCounts['voice'] ?? 0,
      textCount: typeCounts['text'] ?? 0,
      topLocation: topLocation?.$1,
      topLocationCount: topLocation?.$2 ?? 0,
      mostActiveWeekday: weekday,
      mostActiveHour: hour,
      longestStreakDays: streak,
      topMood: mood,
      happiestDay: happiest?.$1,
      happiestDayCount: happiest?.$2 ?? 0,
      totalReactions: reactions,
      distanceKm: distance,
      highlights: highlights,
      albumSuggestions: albums,
    );
  }

  String _periodLabel(WrappedPeriod period, DateTime start) {
    if (period == WrappedPeriod.weekly) {
      return 'Week of ${DateFormat('MMM d').format(start)}';
    }
    return DateFormat('MMMM yyyy').format(start);
  }

  String _subtitle(WrappedPeriod period, int count, int streak) {
    final noun = count == 1 ? 'moment' : 'moments';
    if (period == WrappedPeriod.weekly) {
      return '$count $noun this week${streak > 1 ? ' · $streak-day streak' : ''}';
    }
    return '$count $noun this month${streak > 1 ? ' · $streak-day streak' : ''}';
  }

  Map<String, int> _countByType(List<WrappedMomentEntity> moments) {
    final counts = <String, int>{};
    for (final m in moments) {
      counts[m.type] = (counts[m.type] ?? 0) + 1;
    }
    return counts;
  }

  (String, int)? _topLocation(List<WrappedMomentEntity> moments) {
    final counts = <String, int>{};
    for (final m in moments) {
      final name = m.locationName?.trim();
      if (name == null || name.isEmpty) continue;
      counts[name] = (counts[name] ?? 0) + 1;
    }
    if (counts.isEmpty) return null;
    final top = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return (top.key, top.value);
  }

  String? _mostActiveWeekday(List<WrappedMomentEntity> moments) {
    final counts = List<int>.filled(7, 0);
    for (final m in moments) {
      counts[m.createdAt.weekday - 1]++;
    }
    final max = counts.reduce(math.max);
    if (max == 0) return null;
    const names = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return names[counts.indexOf(max)];
  }

  int? _mostActiveHour(List<WrappedMomentEntity> moments) {
    final counts = List<int>.filled(24, 0);
    for (final m in moments) {
      counts[m.createdAt.hour]++;
    }
    final max = counts.reduce(math.max);
    if (max == 0) return null;
    return counts.indexOf(max);
  }

  int _longestStreak(List<WrappedMomentEntity> moments) {
    final days = moments.map((m) => DateTime(m.createdAt.year, m.createdAt.month, m.createdAt.day)).toSet().toList()
      ..sort();
    if (days.isEmpty) return 0;

    var best = 1;
    var current = 1;
    for (var i = 1; i < days.length; i++) {
      final diff = days[i].difference(days[i - 1]).inDays;
      if (diff == 1) {
        current++;
        best = math.max(best, current);
      } else {
        current = 1;
      }
    }
    return best;
  }

  String? _topMood(List<WrappedMomentEntity> moments) {
    final counts = <String, int>{};
    for (final m in moments) {
      final mood = m.mood?.trim();
      if (mood == null || mood.isEmpty) continue;
      counts[mood] = (counts[mood] ?? 0) + 1;
    }
    if (counts.isEmpty) return null;
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  (DateTime, int)? _happiestDay(List<WrappedMomentEntity> moments) {
    final counts = <DateTime, int>{};
    for (final m in moments) {
      final day = DateTime(m.createdAt.year, m.createdAt.month, m.createdAt.day);
      counts[day] = (counts[day] ?? 0) + 1;
    }
    if (counts.isEmpty) return null;
    final top = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return (top.key, top.value);
  }

  double? _distanceKm(List<WrappedMomentEntity> moments) {
    final located = moments.where((m) => m.latitude != null && m.longitude != null).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (located.length < 2) return null;

    var total = 0.0;
    for (var i = 1; i < located.length; i++) {
      total += _haversineKm(
        located[i - 1].latitude!,
        located[i - 1].longitude!,
        located[i].latitude!,
        located[i].longitude!,
      );
    }
    return total < 0.5 ? null : double.parse(total.toStringAsFixed(1));
  }

  double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = _deg2rad(lat2 - lat1);
    final dLon = _deg2rad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_deg2rad(lat1)) * math.cos(_deg2rad(lat2)) * math.sin(dLon / 2) * math.sin(dLon / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  double _deg2rad(double deg) => deg * math.pi / 180;

  List<WrappedHighlightEntity> _highlights(List<WrappedMomentEntity> moments) {
    final ranked = [...moments]
      ..sort((a, b) {
        final byReactions = b.reactionCount.compareTo(a.reactionCount);
        if (byReactions != 0) return byReactions;
        return b.createdAt.compareTo(a.createdAt);
      });

    return ranked.take(5).map((m) {
      return WrappedHighlightEntity(
        id: m.id,
        caption: m.caption.isNotEmpty ? m.caption : (m.locationName ?? 'Moment'),
        mediaUrl: m.mediaUrl,
        locationName: m.locationName,
        mood: m.mood,
        createdAt: m.createdAt,
        reactionCount: m.reactionCount,
      );
    }).toList();
  }

  List<WrappedAlbumSuggestionEntity> _albumSuggestions(List<WrappedMomentEntity> moments) {
    final suggestions = <WrappedAlbumSuggestionEntity>[];
    final byLocation = <String, List<WrappedMomentEntity>>{};

    for (final m in moments) {
      final name = m.locationName?.trim();
      if (name == null || name.isEmpty) continue;
      byLocation.putIfAbsent(name, () => []).add(m);
    }

    for (final entry in byLocation.entries) {
      final sorted = [...entry.value]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      var cluster = <WrappedMomentEntity>[sorted.first];

      for (var i = 1; i < sorted.length; i++) {
        final gap = sorted[i].createdAt.difference(cluster.last.createdAt).inHours;
        if (gap <= 48) {
          cluster.add(sorted[i]);
        } else {
          if (cluster.length >= 3) {
            suggestions.add(WrappedAlbumSuggestionEntity(
              title: '${entry.key} weekend',
              momentCount: cluster.length,
              locationName: entry.key,
            ));
          }
          cluster = [sorted[i]];
        }
      }
      if (cluster.length >= 3) {
        suggestions.add(WrappedAlbumSuggestionEntity(
          title: '${entry.key} trip',
          momentCount: cluster.length,
          locationName: entry.key,
        ));
      }
    }

    suggestions.sort((a, b) => b.momentCount.compareTo(a.momentCount));
    return suggestions.take(3).toList();
  }
}
