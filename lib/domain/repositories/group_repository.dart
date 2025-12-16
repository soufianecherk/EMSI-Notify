import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/group.dart';

abstract class GroupRepository {
  Future<Either<Failure, List<Group>>> getGroupsList();
}

