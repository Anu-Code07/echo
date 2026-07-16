import 'package:equatable/equatable.dart';

class MemoryPin extends Equatable {
  const MemoryPin({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.caption,
    this.mood,
    this.locationName,
  });

  final String id;
  final double latitude;
  final double longitude;
  final String? caption;
  final String? mood;
  final String? locationName;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, latitude, longitude, caption, mood, locationName, createdAt];
}
