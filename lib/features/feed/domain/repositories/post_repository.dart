import '../entities/post_entity.dart';

abstract class PostRepository {
  Future<List<PostEntity>> getMyActivePosts();

  Future<List<PostEntity>> getFriendsActivePosts();

  @Deprecated('Use getMyActivePosts or getFriendsActivePosts')
  Future<List<PostEntity>> getActivePosts();

  Future<PostEntity> createPost({
    required String caption,
    required String type,
    String? mood,
    String? locationName,
    double? latitude,
    double? longitude,
    List<String>? circleIds,
    List<int>? imageBytes,
    String? imagePath,
    String? videoPath,
    String? voicePath,
  });

  Future<void> addReaction({required String postId, required String emoji});

  Future<int> archiveExpired();
}
