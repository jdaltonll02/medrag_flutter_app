import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/query_entity.dart';

abstract class QueryRepository {
  Future<Either<Failure, QueryEntity>> submitQuery(String question);
  Future<Either<Failure, List<QueryEntity>>> getQueryHistory();
  Future<Either<Failure, void>> deleteQuery(String id);
  Future<Either<Failure, void>> clearHistory();
}
