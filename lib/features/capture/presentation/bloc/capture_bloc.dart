import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/echo_errors.dart';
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
    emit(CaptureUploading(path: event.mediaPath, mediaType: event.mediaType, destination: event.destination));
    try {
      if (event.destination == CaptureDestination.story) {
        final story = await _repository.uploadAndCreateStory(
          mediaPath: event.mediaPath,
          mediaType: event.mediaType,
          caption: event.caption,
        );
        emit(CaptureSuccess(destination: CaptureDestination.story, story: story));
        return;
      }

      final post = await _repository.uploadAndCreatePost(
        mediaPath: event.mediaPath,
        mediaType: event.mediaType,
        caption: event.caption,
        mood: event.mood,
        locationName: event.locationName,
        latitude: event.latitude,
        longitude: event.longitude,
        circleIds: event.circleIds,
      );
      emit(CaptureSuccess(destination: CaptureDestination.feed, post: post));
    } catch (error) {
      emit(CaptureFailure(
        message: friendlyCaptureError(error),
        path: event.mediaPath,
        mediaType: event.mediaType,
      ));
    }
  }
}
