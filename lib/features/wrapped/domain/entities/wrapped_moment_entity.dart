import 'package:equatable/equatable.dart';

class WrappedMomentEntity extends Equatable {
  const WrappedMomentEntity({
    required this.id,
    required this.type,
    required this.createdAt,
    this.caption = '',
    this.mood,
    this.locationName,
    this.mediaUrl,
    this.reactionCount = 0,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String type;
  final String caption;
  final String? mood;
  final String? locationName;
  final String? mediaUrl;
  final DateTime createdAt;
  final int reactionCount;
  final double? latitude;
  final double? longitude;

  @override
  List<Object?> get props => [
        id,
        type,
        caption,
        mood,
        locationName,
        mediaUrl,
        createdAt,
        reactionCount,
        latitude,
        longitude,
      ];
}
