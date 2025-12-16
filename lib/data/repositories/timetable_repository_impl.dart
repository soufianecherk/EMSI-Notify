import 'package:dartz/dartz.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/timetable.dart';
import '../../domain/repositories/timetable_repository.dart';
import '../datasources/timetable_local_datasource.dart';
import '../datasources/timetable_remote_datasource.dart';

class TimeTableRepositoryImpl implements TimeTableRepository {
  final TimeTableRemoteDataSource remoteDataSource;
  final TimeTableLocalDataSource localDataSource;
  final InternetConnectionChecker connectionChecker;

  TimeTableRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.connectionChecker,
  });

  @override
  Future<Either<Failure, List<TimeTable>>> getTimeTable(String groupName) async {
    try {
      final hasConnection = await connectionChecker.hasConnection;
      
      if (hasConnection) {
        final remoteTimeTable = await remoteDataSource.getTimeTable(groupName);
        await localDataSource.cacheTimeTable(remoteTimeTable);
        return Right(remoteTimeTable);
      } else {
        final localTimeTable = await localDataSource.getLastTimeTable();
        return Right(localTimeTable);
      }
    } on Exception catch (e) {
      try {
        final localTimeTable = await localDataSource.getLastTimeTable();
        return Right(localTimeTable);
      } catch (cacheError) {
        return Left(CacheFailure(e.toString()));
      }
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

