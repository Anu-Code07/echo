import 'package:equatable/equatable.dart';

class AlbumEntity extends Equatable {
  const AlbumEntity({
    required this.id,
    required this.userId,
    required this.title,
    required this.createdAt,
    this.coverUrl,
    this.narrative,
    this.memoryCount = 0,
    this.startDate,
    this.endDate,
    this.eventType,
    this.aiGenerated = true,
  });

  final String id;
  final String userId;
  final String title;
  final String? coverUrl;
  final String? narrative;
  final int memoryCount;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? eventType;
  final bool aiGenerated;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        userId,
        title,
        coverUrl,
        narrative,
        memoryCount,
        startDate,
        endDate,
        eventType,
        aiGenerated,
        createdAt,
      ];
}
