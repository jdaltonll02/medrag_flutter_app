import 'package:dartz/dartz.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final FlutterSecureStorage? secureStorage;
  final Box userBox;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    this.secureStorage,
    required this.userBox,
  });

  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) async {
    try {
      final userModel = await remoteDataSource.login(email, password);
      await _persistUser(userModel);
      return Right(userModel);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String specialty,
    required String institution,
    required String password,
  }) async {
    try {
      final userModel = await remoteDataSource.register(
        name: name,
        email: email,
        specialty: specialty,
        institution: institution,
        password: password,
      );
      await _persistUser(userModel);
      return Right(userModel);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
      if (secureStorage != null) {
        await secureStorage!.delete(key: 'auth_token');
      }
      await userBox.clear();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> forgotPassword(String email) async {
    try {
      await remoteDataSource.forgotPassword(email);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    // In a real app, you'd use GoogleSignIn package here to get idToken
    // Then call remoteDataSource.signInWithGoogle(idToken)
    return Left(ServerFailure("Google Sign-In not fully implemented in this demo"));
  }

  @override
  Future<Either<Failure, UserEntity?>> checkAuthState() async {
    try {
      if (userBox.isNotEmpty) {
        // Hive stores data as JSON, retrieve and parse it
        final userData = userBox.getAt(0) as Map<dynamic, dynamic>;
        final userJson = Map<String, dynamic>.from(userData);
        return Right(UserModel.fromJson(userJson));
      }
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  Future<void> _persistUser(UserModel user) async {
    if (secureStorage != null) {
      await secureStorage!.write(key: 'auth_token', value: user.token);
    }
    await userBox.clear();
    // Store as JSON map instead of object
    await userBox.add(user.toJson());
  }
}
