import 'package:equatable/equatable.dart';

class WrappedHighlightEntity extends Equatable {
  const WrappedHighlightEntity({
    required this.id,
    required this.caption,
    this.mediaUrl,
    this.locationName,
    this.mood,
    required this.createdAt,
    required this.reactionCount,
  });

  final String id;
  final String caption;
  final String? mediaUrl;
  final String? locationName;
  final String? mood;
  final DateTime createdAt;
  final int reactionCount;

  @override
  List<Object?> get props => [id, caption, mediaUrl, locationName, mood, createdAt, reactionCount];
}

class WrappedAlbumSuggestionEntity extends Equatable {
  const WrappedAlbumSuggestionEntity({
    required this.title,
    required this.momentCount,
    required this.locationName,
  });

  final String title;
  final int momentCount;
  final String locationName;

  @override
  List<Object?> get props => [title, momentCount, locationName];
}

class WrappedStatsEntity extends Equatable {
  const WrappedStatsEntity({
    required this.periodLabel,
    required this.subtitle,
    required this.totalMoments,
    required this.photoCount,
    required this.videoCount,
    required this.voiceCount,
    required this.textCount,
    this.topLocation,
    this.topLocationCount = 0,
    this.mostActiveWeekday,
    this.mostActiveHour,
    required this.longestStreakDays,
    this.topMood,
    this.happiestDay,
    this.happiestDayCount = 0,
    required this.totalReactions,
    this.distanceKm,
    required this.highlights,
    required this.albumSuggestions,
  });

  final String periodLabel;
  final String subtitle;
  final int totalMoments;
  final int photoCount;
  final int videoCount;
  final int voiceCount;
  final int textCount;
  final String? topLocation;
  final int topLocationCount;
  final String? mostActiveWeekday;
  final int? mostActiveHour;
  final int longestStreakDays;
  final String? topMood;
  final DateTime? happiestDay;
  final int happiestDayCount;
  final int totalReactions;
  final double? distanceKm;
  final List<WrappedHighlightEntity> highlights;
  final List<WrappedAlbumSuggestionEntity> albumSuggestions;

  bool get hasData => totalMoments > 0;

  @override
  List<Object?> get props => [
        periodLabel,
        subtitle,
        totalMoments,
        photoCount,
        videoCount,
        voiceCount,
        textCount,
        topLocation,
        topLocationCount,
        mostActiveWeekday,
        mostActiveHour,
        longestStreakDays,
        topMood,
        happiestDay,
        happiestDayCount,
        totalReactions,
        distanceKm,
        highlights,
        albumSuggestions,
      ];
}
