import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/echo_errors.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../data/repositories/profile_repository_impl.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._repository) : super(const ProfileInitial()) {
    on<ProfileLoadRequested>(_onLoad);
    on<ProfileAvatarUpdateRequested>(_onAvatarUpdate);
    on<ProfileAvatarRemoveRequested>(_onAvatarRemove);
    on<ProfileDisplayNameUpdateRequested>(_onDisplayNameUpdate);
  }

  final ProfileRepository _repository;

  Future<void> _onLoad(ProfileLoadRequested event, Emitter<ProfileState> emit) async {
    emit(const ProfileLoading());
    try {
      final profile = await _repository.getCurrentProfile();
      if (profile == null) {
        emit(const ProfileEmpty());
        return;
      }
      emit(ProfileLoaded(profile));
    } catch (_) {
      emit(const ProfileEmpty());
    }
  }

  Future<void> _onAvatarUpdate(ProfileAvatarUpdateRequested event, Emitter<ProfileState> emit) async {
    final current = state;
    if (current is! ProfileLoaded) return;

    emit(current.copyWith(isUpdatingAvatar: true, clearMessage: true));
    try {
      final profile = await _repository.updateAvatar(localPath: event.localPath);
      emit(ProfileLoaded(profile, message: 'Profile photo updated'));
    } catch (error) {
      emit(current.copyWith(
        isUpdatingAvatar: false,
        message: friendlySupabaseError(error),
      ));
    }
  }

  Future<void> _onAvatarRemove(ProfileAvatarRemoveRequested event, Emitter<ProfileState> emit) async {
    final current = state;
    if (current is! ProfileLoaded) return;

    emit(current.copyWith(isUpdatingAvatar: true, clearMessage: true));
    try {
      final profile = await _repository.removeAvatar();
      emit(ProfileLoaded(profile, message: 'Profile photo removed'));
    } catch (error) {
      emit(current.copyWith(
        isUpdatingAvatar: false,
        message: friendlySupabaseError(error),
      ));
    }
  }

  Future<void> _onDisplayNameUpdate(ProfileDisplayNameUpdateRequested event, Emitter<ProfileState> emit) async {
    final current = state;
    if (current is! ProfileLoaded) return;

    try {
      final profile = await _repository.updateDisplayName(event.displayName);
      emit(ProfileLoaded(profile, message: 'Display name updated'));
    } catch (error) {
      emit(current.copyWith(message: friendlySupabaseError(error)));
    }
  }
}
