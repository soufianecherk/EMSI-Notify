import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/timetable.dart';

abstract class TimeTableRepository {
  Future<Either<Failure, List<TimeTable>>> getTimeTable(String groupName);
}

