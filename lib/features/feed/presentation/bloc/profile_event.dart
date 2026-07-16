part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

final class ProfileLoadRequested extends ProfileEvent {
  const ProfileLoadRequested();
}

final class ProfileAvatarUpdateRequested extends ProfileEvent {
  const ProfileAvatarUpdateRequested(this.localPath);

  final String localPath;

  @override
  List<Object?> get props => [localPath];
}

final class ProfileAvatarRemoveRequested extends ProfileEvent {
  const ProfileAvatarRemoveRequested();
}

final class ProfileDisplayNameUpdateRequested extends ProfileEvent {
  const ProfileDisplayNameUpdateRequested(this.displayName);

  final String displayName;

  @override
  List<Object?> get props => [displayName];
}
