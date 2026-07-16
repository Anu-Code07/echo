part of 'profile_bloc.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded(this.profile, {this.isUpdatingAvatar = false, this.message});

  final UserProfile profile;
  final bool isUpdatingAvatar;
  final String? message;

  ProfileLoaded copyWith({
    UserProfile? profile,
    bool? isUpdatingAvatar,
    String? message,
    bool clearMessage = false,
  }) {
    return ProfileLoaded(
      profile ?? this.profile,
      isUpdatingAvatar: isUpdatingAvatar ?? this.isUpdatingAvatar,
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [profile, isUpdatingAvatar, message];
}

final class ProfileEmpty extends ProfileState {
  const ProfileEmpty();
}
