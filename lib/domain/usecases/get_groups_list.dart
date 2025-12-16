import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/group.dart';
import '../repositories/group_repository.dart';

class GetGroupsList implements UseCase<List<Group>, NoParams> {
  final GroupRepository repository;

  GetGroupsList(this.repository);

  @override
  Future<Either<Failure, List<Group>>> call(NoParams params) async {
    return await repository.getGroupsList();
  }
}

