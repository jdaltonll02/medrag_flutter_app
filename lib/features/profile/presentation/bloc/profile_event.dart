import 'package:equatable/equatable.dart';
import 'package:medrag/features/profile/domain/entities/profile_entity.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProfileFetched extends ProfileEvent {}

class ProfileUpdatedEvent extends ProfileEvent {
  final ProfileEntity profile;

  const ProfileUpdatedEvent(this.profile);

  @override
  List<Object?> get props => [profile];
}

class AvatarChanged extends ProfileEvent {
  final String filePath;

  const AvatarChanged(this.filePath);

  @override
  List<Object?> get props => [filePath];
}
