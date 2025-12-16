import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/timetable.dart';
import '../repositories/timetable_repository.dart';

class GetTimeTable implements UseCase<List<TimeTable>, String> {
  final TimeTableRepository repository;

  GetTimeTable(this.repository);

  @override
  Future<Either<Failure, List<TimeTable>>> call(String groupName) async {
    return await repository.getTimeTable(groupName);
  }
}

