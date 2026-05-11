import '../../domain/entities/profile_entity.dart';

class ProfileModel extends ProfileEntity {
  const ProfileModel({
    required super.id,
    required super.name,
    required super.email,
    required super.specialty,
    required super.institution,
    super.avatarUrl,
    required super.createdAt,
    required super.token,
    super.bio,
    super.phone,
    super.totalQueries,
    super.weeklyQueries,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final createdAtRaw = json['createdAt'] as String?;
    return ProfileModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      specialty: json['specialty'] as String? ?? '',
      institution: json['institution'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      createdAt: createdAtRaw != null ? DateTime.parse(createdAtRaw) : DateTime.now(),
      token: json['token'] as String? ?? '',
      bio: json['bio'] as String?,
      phone: json['phone'] as String?,
      totalQueries: json['totalQueries'] as int? ?? 0,
      weeklyQueries: json['weeklyQueries'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'specialty': specialty,
      'institution': institution,
      'avatarUrl': avatarUrl,
      'createdAt': createdAt.toIso8601String(),
      'token': token,
      'bio': bio,
      'phone': phone,
      'totalQueries': totalQueries,
      'weeklyQueries': weeklyQueries,
    };
  }
}
