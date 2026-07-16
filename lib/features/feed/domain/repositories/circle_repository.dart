import '../entities/circle_entity.dart';

abstract class CircleRepository {
  Future<List<CircleEntity>> getCircles();
}
