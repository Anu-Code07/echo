import '../entities/memory_pin.dart';

abstract class MapRepository {
  Future<List<MemoryPin>> getMemoryPins();
}
