part of 'capture_bloc.dart';

sealed class CaptureState extends Equatable {
  const CaptureState();

  @override
  List<Object?> get props => [];
}

final class CaptureInitial extends CaptureState {
  const CaptureInitial();
}

final class CapturePicking extends CaptureState {
  const CapturePicking();
}

final class CaptureRecording extends CaptureState {
  const CaptureRecording();
}

final class CaptureMediaSelected extends CaptureState {
  const CaptureMediaSelected({required this.path, required this.mediaType});

  final String path;
  final CaptureMediaType mediaType;

  @override
  List<Object?> get props => [path, mediaType];
}

final class CaptureUploading extends CaptureState {
  const CaptureUploading({
    required this.path,
    required this.mediaType,
    required this.destination,
  });

  final String path;
  final CaptureMediaType mediaType;
  final CaptureDestination destination;

  @override
  List<Object?> get props => [path, mediaType, destination];
}

final class CaptureSuccess extends CaptureState {
  const CaptureSuccess({
    required this.destination,
    this.post,
    this.story,
    this.optimistic = false,
    this.localMediaPath,
  });

  final CaptureDestination destination;
  final PostEntity? post;
  final StoryEntity? story;
  final bool optimistic;
  final String? localMediaPath;

  @override
  List<Object?> get props => [destination, post, story, optimistic, localMediaPath];
}

/// Background upload finished (success or failure).
final class CaptureUploadSettled extends CaptureState {
  const CaptureUploadSettled({
    required this.destination,
    required this.localId,
    this.post,
    this.story,
    this.errorMessage,
  });

  final CaptureDestination destination;
  final String localId;
  final PostEntity? post;
  final StoryEntity? story;
  final String? errorMessage;

  bool get failed => errorMessage != null;

  @override
  List<Object?> get props => [destination, localId, post, story, errorMessage];
}

final class CaptureFailure extends CaptureState {
  const CaptureFailure({
    required this.message,
    this.path,
    this.mediaType,
  });

  final String message;
  final String? path;
  final CaptureMediaType? mediaType;

  @override
  List<Object?> get props => [message, path, mediaType];
}
