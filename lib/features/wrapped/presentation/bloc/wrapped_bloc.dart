import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/wrapped_stats_entity.dart';
import '../../domain/repositories/wrapped_repository.dart';
import '../../domain/usecases/compute_wrapped_stats.dart';

part 'wrapped_event.dart';
part 'wrapped_state.dart';

class WrappedBloc extends Bloc<WrappedEvent, WrappedState> {
  WrappedBloc(this._repository, this._computeStats) : super(const WrappedInitial()) {
    on<WrappedLoadRequested>(_onLoad);
  }

  final WrappedRepository _repository;
  final ComputeWrappedStatsUseCase _computeStats;

  Future<void> _onLoad(WrappedLoadRequested event, Emitter<WrappedState> emit) async {
    emit(const WrappedLoading());
    try {
      final now = DateTime.now();
      final range = _rangeFor(event.period, now);
      final moments = await _repository.getMoments(period: event.period);
      final stats = _computeStats(
        period: event.period,
        moments: moments,
        rangeStart: range.start,
        rangeEnd: range.end,
      );

      if (!stats.hasData) {
        emit(WrappedEmpty(period: event.period));
        return;
      }
      emit(WrappedLoaded(stats: stats, period: event.period));
    } catch (error) {
      emit(WrappedFailure(error.toString()));
    }
  }

  ({DateTime start, DateTime end}) _rangeFor(WrappedPeriod period, DateTime now) {
    if (period == WrappedPeriod.weekly) {
      final weekday = now.weekday;
      final start = DateTime(now.year, now.month, now.day).subtract(Duration(days: weekday - 1));
      final end = start.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
      return (start: start, end: end);
    }

    final start = DateTime(now.year, now.month);
    final end = DateTime(now.year, now.month + 1).subtract(const Duration(seconds: 1));
    return (start: start, end: end);
  }
}
