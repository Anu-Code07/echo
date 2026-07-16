import '../entities/album_entity.dart';
import '../entities/memory_entity.dart';

abstract class MemoryRepository {
  Future<List<MemoryEntity>> getMemories();

  Future<List<AlbumEntity>> getAlbums();
}
