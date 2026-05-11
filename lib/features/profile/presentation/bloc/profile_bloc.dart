import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository? repository;

  ProfileBloc({this.repository}) : super(ProfileInitial()) {
    on<ProfileFetched>(_onProfileFetched);
    on<ProfileUpdatedEvent>(_onProfileUpdated);
    on<AvatarChanged>(_onAvatarChanged);
  }

  Future<void> _onProfileFetched(
    ProfileFetched event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    if (repository == null) {
      emit(const ProfileError("Profile repository not initialized"));
      return;
    }

    final result = await repository!.getProfile();
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) => emit(ProfileLoaded(profile)),
    );
  }

  Future<void> _onProfileUpdated(
    ProfileUpdatedEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileUpdating());
    if (repository == null) return;

    final result = await repository!.updateProfile(event.profile);
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) => emit(ProfileUpdated(profile)),
    );
  }

  Future<void> _onAvatarChanged(
    AvatarChanged event,
    Emitter<ProfileState> emit,
  ) async {
    if (repository == null) return;

    final current = state;
    ProfileEntity? currentProfile;
    if (current is ProfileLoaded) {
      currentProfile = current.profile;
    } else if (current is ProfileUpdated) {
      currentProfile = current.profile;
    }
    if (currentProfile == null) return;
    
    final result = await repository!.uploadAvatar(event.filePath);
    await result.fold(
      (failure) async => emit(ProfileError(failure.message)),
      (newUrl) async {
        final updatedProfile = ProfileEntity(
          id: currentProfile!.id,
          name: currentProfile.name,
          email: currentProfile.email,
          specialty: currentProfile.specialty,
          institution: currentProfile.institution,
          avatarUrl: newUrl,
          createdAt: currentProfile.createdAt,
          token: currentProfile.token,
          bio: currentProfile.bio,
          phone: currentProfile.phone,
          totalQueries: currentProfile.totalQueries,
          weeklyQueries: currentProfile.weeklyQueries,
        );

        final saveResult = await repository!.updateProfile(updatedProfile);
        saveResult.fold(
          (failure) => emit(ProfileError(failure.message)),
          (profile) => emit(ProfileLoaded(profile)),
        );
      },
    );
  }
}
