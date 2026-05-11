import 'package:dartz/dartz.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/query_entity.dart';
import '../../domain/repositories/query_repository.dart';
import '../datasources/query_remote_datasource.dart';
import '../models/query_model.dart';

class QueryRepositoryImpl implements QueryRepository {
  final QueryRemoteDataSource remoteDataSource;
  final Box historyBox;

  QueryRepositoryImpl({
    required this.remoteDataSource,
    required this.historyBox,
  });

  @override
  Future<Either<Failure, QueryEntity>> submitQuery(String question) async {
    try {
      final queryModel = await remoteDataSource.submitQuery(question);
      // Cache the new query as JSON
      await historyBox.put(queryModel.id, queryModel.toJson());
      return Right(queryModel);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<QueryEntity>>> getQueryHistory() async {
    try {
      // Try fetching from remote
      try {
        final remoteHistory = await remoteDataSource.getQueryHistory();
        // Update cache with JSON
        await historyBox.clear();
        for (var query in remoteHistory) {
          await historyBox.put(query.id, query.toJson());
        }
        return Right(remoteHistory);
      } catch (e) {
        // If remote fails, return cached history
        if (historyBox.isNotEmpty) {
          final cachedHistory = historyBox.values
              .map((item) {
                final json = Map<String, dynamic>.from(item as Map<dynamic, dynamic>);
                return QueryModel.fromJson(json);
              })
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return Right(cachedHistory);
        }
        rethrow;
      }
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteQuery(String id) async {
    try {
      await remoteDataSource.deleteQuery(id);
      await historyBox.delete(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> clearHistory() async {
    try {
      await remoteDataSource.clearHistory();
      await historyBox.clear();
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
