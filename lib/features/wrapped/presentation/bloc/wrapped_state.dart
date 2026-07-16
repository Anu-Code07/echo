part of 'wrapped_bloc.dart';

sealed class WrappedState extends Equatable {
  const WrappedState();

  @override
  List<Object?> get props => [];
}

final class WrappedInitial extends WrappedState {
  const WrappedInitial();
}

final class WrappedLoading extends WrappedState {
  const WrappedLoading();
}

final class WrappedLoaded extends WrappedState {
  const WrappedLoaded({
    required this.stats,
    required this.period,
  });

  final WrappedStatsEntity stats;
  final WrappedPeriod period;

  @override
  List<Object?> get props => [stats, period];
}

final class WrappedEmpty extends WrappedState {
  const WrappedEmpty({required this.period});

  final WrappedPeriod period;

  @override
  List<Object?> get props => [period];
}

final class WrappedFailure extends WrappedState {
  const WrappedFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
