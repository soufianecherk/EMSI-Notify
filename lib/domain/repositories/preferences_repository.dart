import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';

abstract class PreferencesRepository {
  Future<Either<Failure, String?>> getGroupName();
  Future<Either<Failure, void>> saveGroupName(String groupName);
  Future<Either<Failure, void>> removeGroupName();
  
  Future<Either<Failure, String?>> getNotificationTopic();
  Future<Either<Failure, void>> saveNotificationTopic(String topic);
  Future<Either<Failure, void>> removeNotificationTopic();
  
  Future<Either<Failure, String?>> getLastUpdate();
  Future<Either<Failure, void>> saveLastUpdate(String lastUpdate);
}

