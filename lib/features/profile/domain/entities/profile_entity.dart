import 'package:equatable/equatable.dart';
import '../../../auth/domain/entities/user_entity.dart';

class ProfileEntity extends UserEntity {
  final String? bio;
  final String? phone;
  final int totalQueries;
  final int weeklyQueries;

  const ProfileEntity({
    required super.id,
    required super.name,
    required super.email,
    required super.specialty,
    required super.institution,
    super.avatarUrl,
    required super.createdAt,
    required super.token,
    this.bio,
    this.phone,
    this.totalQueries = 0,
    this.weeklyQueries = 0,
  });

  @override
  List<Object?> get props => [
        ...super.props,
        bio,
        phone,
        totalQueries,
        weeklyQueries,
      ];
}
