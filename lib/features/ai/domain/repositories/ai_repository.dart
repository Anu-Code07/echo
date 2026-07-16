import '../entities/ai_content_entity.dart';

abstract class AiRepository {
  Future<AiContentEntity> getOrGenerate(String jobType);
  Future<List<AiContentEntity>> listByType(String jobType);
}
