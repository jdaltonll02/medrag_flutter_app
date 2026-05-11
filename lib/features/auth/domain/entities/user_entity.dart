import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String specialty;
  final String institution;
  final String? avatarUrl;
  final DateTime createdAt;
  final String token;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.specialty,
    required this.institution,
    this.avatarUrl,
    required this.createdAt,
    required this.token,
  });

  @override
  List<Object?> get props => [id, name, email, specialty, institution, avatarUrl, createdAt, token];
}
