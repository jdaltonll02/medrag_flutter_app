import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/query_repository.dart';

class DeleteQueryUseCase {
  final QueryRepository repository;

  DeleteQueryUseCase(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteQuery(id);
  }
}
