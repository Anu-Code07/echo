import '../entities/wrapped_moment_entity.dart';

enum WrappedPeriod { weekly, monthly }

abstract class WrappedRepository {
  Future<List<WrappedMomentEntity>> getMoments({
    required WrappedPeriod period,
    DateTime? referenceDate,
  });
}
