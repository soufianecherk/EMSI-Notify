import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../domain/repositories/preferences_repository.dart';
import '../datasources/preferences_local_datasource.dart';

class PreferencesRepositoryImpl implements PreferencesRepository {
  final PreferencesLocalDataSource localDataSource;

  PreferencesRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, String?>> getGroupName() async {
    try {
      final groupName = await localDataSource.getGroupName();
      return Right(groupName);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveGroupName(String groupName) async {
    try {
      await localDataSource.saveGroupName(groupName);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removeGroupName() async {
    try {
      await localDataSource.removeGroupName();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String?>> getNotificationTopic() async {
    try {
      final topic = await localDataSource.getNotificationTopic();
      return Right(topic);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveNotificationTopic(String topic) async {
    try {
      await localDataSource.saveNotificationTopic(topic);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removeNotificationTopic() async {
    try {
      await localDataSource.removeNotificationTopic();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String?>> getLastUpdate() async {
    try {
      final lastUpdate = await localDataSource.getLastUpdate();
      return Right(lastUpdate);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveLastUpdate(String lastUpdate) async {
    try {
      await localDataSource.saveLastUpdate(lastUpdate);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}

