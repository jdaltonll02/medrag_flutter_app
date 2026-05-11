import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call({
    required String name,
    required String email,
    required String specialty,
    required String institution,
    required String password,
  }) async {
    return await repository.register(
      name: name,
      email: email,
      specialty: specialty,
      institution: institution,
      password: password,
    );
  }
}
