import 'package:equatable/equatable.dart';

class DailyJournalHighlightEntity extends Equatable {
  const DailyJournalHighlightEntity({
    required this.label,
    required this.createdAt,
    this.mediaUrl,
    this.mood,
    this.locationName,
  });

  final String label;
  final DateTime createdAt;
  final String? mediaUrl;
  final String? mood;
  final String? locationName;

  @override
  List<Object?> get props => [label, createdAt, mediaUrl, mood, locationName];
}

class DailyJournalEntity extends Equatable {
  const DailyJournalEntity({
    required this.momentCount,
    required this.introLine,
    this.topPlace,
    this.mood,
    required this.highlights,
    required this.closingLine,
  });

  final int momentCount;
  final String introLine;
  final String? topPlace;
  final String? mood;
  final List<DailyJournalHighlightEntity> highlights;
  final String closingLine;

  bool get hasMoments => momentCount > 0;

  @override
  List<Object?> get props => [momentCount, introLine, topPlace, mood, highlights, closingLine];
}
