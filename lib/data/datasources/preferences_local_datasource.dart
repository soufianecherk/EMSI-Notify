import 'package:shared_preferences/shared_preferences.dart';

abstract class PreferencesLocalDataSource {
  Future<String?> getGroupName();
  Future<void> saveGroupName(String groupName);
  Future<void> removeGroupName();

  Future<String?> getNotificationTopic();
  Future<void> saveNotificationTopic(String topic);
  Future<void> removeNotificationTopic();

  Future<String?> getLastUpdate();
  Future<void> saveLastUpdate(String lastUpdate);
}

class PreferencesLocalDataSourceImpl implements PreferencesLocalDataSource {
  final SharedPreferences sharedPreferences;

  PreferencesLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<String?> getGroupName() async {
    return sharedPreferences.getString("gname");
  }

  @override
  Future<void> saveGroupName(String groupName) async {
    await sharedPreferences.setString("gname", groupName);
  }

  @override
  Future<void> removeGroupName() async {
    await sharedPreferences.remove("gname");
  }

  @override
  Future<String?> getNotificationTopic() async {
    return sharedPreferences.getString("not");
  }

  @override
  Future<void> saveNotificationTopic(String topic) async {
    await sharedPreferences.setString("not", topic);
  }

  @override
  Future<void> removeNotificationTopic() async {
    await sharedPreferences.remove("not");
  }

  @override
  Future<String?> getLastUpdate() async {
    return sharedPreferences.getString("LU");
  }

  @override
  Future<void> saveLastUpdate(String lastUpdate) async {
    await sharedPreferences.setString("LU", lastUpdate);
  }
}

