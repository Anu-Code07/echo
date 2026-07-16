import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/echo_errors.dart';
import '../../../../core/location/echo_location_service.dart';
import '../../../feed/domain/entities/post_entity.dart';
import '../../../stories/domain/entities/story_entity.dart';
import '../../domain/repositories/capture_repository.dart';

part 'capture_event.dart';
part 'capture_state.dart';

class CaptureBloc extends Bloc<CaptureEvent, CaptureState> {
  CaptureBloc(this._repository) : super(const CaptureInitial()) {
    on<CapturePickPhotoRequested>(_onPickPhoto);
    on<CapturePickVideoRequested>(_onPickVideo);
    on<CaptureRecordVoiceRequested>(_onRecordVoice);
    on<CaptureSubmitRequested>(_onSubmit);
  }

  final CaptureRepository _repository;

  Future<void> _onPickPhoto(CapturePickPhotoRequested event, Emitter<CaptureState> emit) async {
    await _pick(() => _repository.pickPhoto(), emit);
  }

  Future<void> _onPickVideo(CapturePickVideoRequested event, Emitter<CaptureState> emit) async {
    await _pick(() => _repository.pickVideo(), emit);
  }

  Future<void> _onRecordVoice(CaptureRecordVoiceRequested event, Emitter<CaptureState> emit) async {
    if (state is CaptureFailure) emit(const CaptureInitial());
    emit(const CaptureRecording());
    try {
      final media = await _repository.recordVoice();
      if (media == null) {
        emit(const CaptureInitial());
        return;
      }
      emit(CaptureMediaSelected(path: media.path, mediaType: media.type));
    } catch (error) {
      emit(CaptureFailure(message: friendlyCaptureError(error)));
    }
  }

  Future<void> _pick(Future<CaptureMedia?> Function() action, Emitter<CaptureState> emit) async {
    if (state is CaptureFailure) emit(const CaptureInitial());
    emit(const CapturePicking());
    try {
      final media = await action();
      if (media == null) {
        emit(const CaptureInitial());
        return;
      }
      emit(CaptureMediaSelected(path: media.path, mediaType: media.type));
    } catch (error) {
      emit(CaptureFailure(message: friendlyCaptureError(error)));
    }
  }

  Future<void> _onSubmit(CaptureSubmitRequested event, Emitter<CaptureState> emit) async {
    final localId = 'local_${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now();

    // Optimistic: feel instant — navigate immediately, upload in background.
    if (event.destination == CaptureDestination.story) {
      final optimisticStory = StoryEntity(
        id: localId,
        authorId: 'me',
        authorName: 'You',
        type: _typeString(event.mediaType),
        mediaUrl: event.mediaPath,
        caption: event.caption,
        createdAt: now,
        expiresAt: now.add(const Duration(hours: 24)),
      );
      emit(CaptureSuccess(
        destination: CaptureDestination.story,
        story: optimisticStory,
        optimistic: true,
        localMediaPath: event.mediaPath,
      ));
    } else {
      final optimisticPost = PostEntity(
        id: localId,
        authorId: 'me',
        authorName: 'You',
        caption: event.caption,
        mood: event.mood,
        locationName: event.locationName,
        type: _typeString(event.mediaType),
        mediaUrl: event.mediaPath,
        createdAt: now,
        expiresAt: now.add(const Duration(hours: 24)),
      );
      emit(CaptureSuccess(
        destination: CaptureDestination.feed,
        post: optimisticPost,
        optimistic: true,
        localMediaPath: event.mediaPath,
      ));
    }

    try {
      CaptureLocation? location;
      if (event.destination == CaptureDestination.feed) {
        location = await EchoLocationService.current();
      }

      if (event.destination == CaptureDestination.story) {
        final story = await _repository.uploadAndCreateStory(
          mediaPath: event.mediaPath,
          mediaType: event.mediaType,
          caption: event.caption,
        );
        emit(CaptureUploadSettled(
          destination: CaptureDestination.story,
          localId: localId,
          story: story,
        ));
        return;
      }

      final post = await _repository.uploadAndCreatePost(
        mediaPath: event.mediaPath,
        mediaType: event.mediaType,
        caption: event.caption,
        mood: event.mood,
        locationName: location?.locationName ?? event.locationName,
        latitude: location?.latitude ?? event.latitude,
        longitude: location?.longitude ?? event.longitude,
        circleIds: event.circleIds,
      );
      emit(CaptureUploadSettled(
        destination: CaptureDestination.feed,
        localId: localId,
        post: post,
      ));
    } catch (error, stackTrace) {
      // ignore: avoid_print
      print('CaptureSubmit failed: $error\n$stackTrace');
      emit(CaptureUploadSettled(
        destination: event.destination,
        localId: localId,
        errorMessage: friendlyCaptureError(error),
      ));
    }
  }

  String _typeString(CaptureMediaType mediaType) => switch (mediaType) {
        CaptureMediaType.photo => 'photo',
        CaptureMediaType.video => 'video',
        CaptureMediaType.voice => 'voice',
      };
}
