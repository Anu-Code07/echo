import '../../../feed/domain/entities/post_entity.dart';
import '../../../stories/domain/entities/story_entity.dart';

enum CaptureMediaType { photo, video, voice }

enum CaptureDestination { story, feed }

class CaptureMedia {
  const CaptureMedia({required this.path, required this.type});

  final String path;
  final CaptureMediaType type;
}

abstract class CaptureRepository {
  Future<CaptureMedia?> pickPhoto();
  Future<CaptureMedia?> pickVideo();
  Future<CaptureMedia?> recordVoice();

  Future<PostEntity> uploadAndCreatePost({
    required String mediaPath,
    required CaptureMediaType mediaType,
    required String caption,
    String? mood,
    String? locationName,
    double? latitude,
    double? longitude,
    List<String>? circleIds,
  });

  Future<StoryEntity> uploadAndCreateStory({
    required String mediaPath,
    required CaptureMediaType mediaType,
    String caption = '',
  });
}
