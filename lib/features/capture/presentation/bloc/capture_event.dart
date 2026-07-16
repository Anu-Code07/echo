part of 'capture_bloc.dart';

sealed class CaptureEvent extends Equatable {
  const CaptureEvent();

  @override
  List<Object?> get props => [];
}

final class CapturePickPhotoRequested extends CaptureEvent {
  const CapturePickPhotoRequested();
}

final class CapturePickVideoRequested extends CaptureEvent {
  const CapturePickVideoRequested();
}

final class CaptureRecordVoiceRequested extends CaptureEvent {
  const CaptureRecordVoiceRequested();
}

final class CaptureSubmitRequested extends CaptureEvent {
  const CaptureSubmitRequested({
    required this.mediaPath,
    required this.mediaType,
    required this.destination,
    required this.caption,
    this.mood,
    this.locationName,
    this.latitude,
    this.longitude,
    this.circleIds,
  });

  final String mediaPath;
  final CaptureMediaType mediaType;
  final CaptureDestination destination;
  final String caption;
  final String? mood;
  final String? locationName;
  final double? latitude;
  final double? longitude;
  final List<String>? circleIds;

  @override
  List<Object?> get props => [mediaPath, mediaType, destination, caption, mood, locationName, latitude, longitude, circleIds];
}
