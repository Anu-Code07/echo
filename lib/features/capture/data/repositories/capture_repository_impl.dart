import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../feed/domain/entities/post_entity.dart';
import '../../../feed/domain/repositories/post_repository.dart';
import '../../../stories/domain/entities/story_entity.dart';
import '../../../stories/domain/repositories/story_repository.dart';
import '../../domain/repositories/capture_repository.dart';

class CaptureRepositoryImpl implements CaptureRepository {
  CaptureRepositoryImpl(
    this._postRepository,
    this._storyRepository, {
    ImagePicker? imagePicker,
    AudioRecorder? recorder,
  })  : _imagePicker = imagePicker ?? ImagePicker(),
        _recorder = recorder ?? AudioRecorder();

  final PostRepository _postRepository;
  final StoryRepository _storyRepository;
  final ImagePicker _imagePicker;
  final AudioRecorder _recorder;

  @override
  Future<CaptureMedia?> pickPhoto() => _pickImage(isVideo: false);

  @override
  Future<CaptureMedia?> pickVideo() => _pickImage(isVideo: true);

  Future<CaptureMedia?> _pickImage({required bool isVideo}) async {
    try {
      final fromCamera = isVideo
          ? await _imagePicker.pickVideo(source: ImageSource.camera, maxDuration: const Duration(seconds: 60))
          : await _imagePicker.pickImage(
              source: ImageSource.camera,
              imageQuality: 85,
              preferredCameraDevice: CameraDevice.rear,
              requestFullMetadata: false,
            );
      if (fromCamera != null) {
        return CaptureMedia(
          path: fromCamera.path,
          type: isVideo ? CaptureMediaType.video : CaptureMediaType.photo,
        );
      }
      return null;
    } on PlatformException catch (error) {
      final noCamera = error.code.toLowerCase().contains('camera') ||
          (error.message ?? '').toLowerCase().contains('camera') ||
          error.code == 'no_available_camera';
      if (!noCamera) rethrow;

      final fromGallery = isVideo
          ? await _imagePicker.pickVideo(source: ImageSource.gallery, maxDuration: const Duration(seconds: 60))
          : await _imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (fromGallery == null) return null;
      return CaptureMedia(
        path: fromGallery.path,
        type: isVideo ? CaptureMediaType.video : CaptureMediaType.photo,
      );
    }
  }

  @override
  Future<CaptureMedia?> recordVoice() async {
    if (!await _recorder.hasPermission()) {
      throw PlatformException(code: 'permission_denied', message: 'Microphone permission is required for voice notes.');
    }
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/echo_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
    await Future<void>.delayed(const Duration(seconds: 4));
    final recorded = await _recorder.stop();
    if (recorded == null) return null;
    return CaptureMedia(path: recorded, type: CaptureMediaType.voice);
  }

  @override
  Future<PostEntity> uploadAndCreatePost({
    required String mediaPath,
    required CaptureMediaType mediaType,
    required String caption,
    String? mood,
    String? locationName,
    double? latitude,
    double? longitude,
    List<String>? circleIds,
  }) {
    final type = _mediaTypeString(mediaType);

    return _postRepository.createPost(
      caption: caption,
      type: type,
      mood: mood,
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
      circleIds: circleIds,
      imagePath: mediaType == CaptureMediaType.photo ? mediaPath : null,
      videoPath: mediaType == CaptureMediaType.video ? mediaPath : null,
      voicePath: mediaType == CaptureMediaType.voice ? mediaPath : null,
    );
  }

  @override
  Future<StoryEntity> uploadAndCreateStory({
    required String mediaPath,
    required CaptureMediaType mediaType,
    String caption = '',
  }) {
    return _storyRepository.createStory(
      type: _mediaTypeString(mediaType),
      localPath: mediaPath,
      caption: caption,
    );
  }

  String _mediaTypeString(CaptureMediaType mediaType) => switch (mediaType) {
        CaptureMediaType.photo => 'photo',
        CaptureMediaType.video => 'video',
        CaptureMediaType.voice => 'voice',
      };
}
