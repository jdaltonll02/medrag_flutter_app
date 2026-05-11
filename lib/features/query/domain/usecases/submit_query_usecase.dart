import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/query_entity.dart';
import '../repositories/query_repository.dart';

class SubmitQueryUseCase {
  final QueryRepository repository;

  SubmitQueryUseCase(this.repository);

  Future<Either<Failure, QueryEntity>> call(String question) async {
    return await repository.submitQuery(question);
  }
}
