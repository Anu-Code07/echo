part of 'wrapped_bloc.dart';

sealed class WrappedEvent extends Equatable {
  const WrappedEvent();

  @override
  List<Object?> get props => [];
}

final class WrappedLoadRequested extends WrappedEvent {
  const WrappedLoadRequested({this.period = WrappedPeriod.monthly});

  final WrappedPeriod period;

  @override
  List<Object?> get props => [period];
}
