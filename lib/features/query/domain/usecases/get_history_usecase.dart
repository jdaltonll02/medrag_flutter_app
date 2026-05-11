import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/query_entity.dart';
import '../repositories/query_repository.dart';

class GetHistoryUseCase {
  final QueryRepository repository;

  GetHistoryUseCase(this.repository);

  Future<Either<Failure, List<QueryEntity>>> call() async {
    return await repository.getQueryHistory();
  }
}
