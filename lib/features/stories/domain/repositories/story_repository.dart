import '../entities/story_entity.dart';

abstract class StoryRepository {
  Future<List<StoryGroupEntity>> getActiveStoryGroups();

  Future<StoryEntity> createStory({
    required String type,
    required String localPath,
    String caption = '',
  });
}
