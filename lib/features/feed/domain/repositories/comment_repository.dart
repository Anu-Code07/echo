import '../entities/comment_entity.dart';

abstract class CommentRepository {
  Future<List<CommentEntity>> getComments(String postId);
  Future<void> addComment({required String postId, required String body});
}
