import 'dart:convert';
import 'package:api_cache_manager/api_cache_manager.dart';
import 'package:api_cache_manager/models/cache_db_model.dart';
import '../models/timetable_model.dart';

abstract class TimeTableLocalDataSource {
  Future<List<TimeTableModel>> getLastTimeTable();
  Future<void> cacheTimeTable(List<TimeTableModel> timeTable);
}

class TimeTableLocalDataSourceImpl implements TimeTableLocalDataSource {
  @override
  Future<List<TimeTableModel>> getLastTimeTable() async {
    final cacheData = await APICacheManager().getCacheData("API_TT");
    final List<dynamic> jsonList = json.decode(cacheData.syncData);
    return TimeTableModel.fromJsonList(jsonList);
  }

  @override
  Future<void> cacheTimeTable(List<TimeTableModel> timeTable) async {
    final jsonString = json.encode(timeTable.map((tt) => tt.toJson()).toList());
    final cacheDBModel = APICacheDBModel(
      key: "API_TT",
      syncData: jsonString,
    );
    await APICacheManager().addCacheData(cacheDBModel);
  }
}

