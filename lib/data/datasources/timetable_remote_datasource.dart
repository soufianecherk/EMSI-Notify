import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../models/timetable_model.dart';

abstract class TimeTableRemoteDataSource {
  Future<List<TimeTableModel>> getTimeTable(String groupName);
}

class TimeTableRemoteDataSourceImpl implements TimeTableRemoteDataSource {
  final http.Client client;

  TimeTableRemoteDataSourceImpl({required this.client});

  @override
  Future<List<TimeTableModel>> getTimeTable(String groupName) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('TimeTable')
          .doc(groupName)
          .collection('entries')
          .orderBy('id')
          .get();

      return snapshot.docs
          .map((doc) => TimeTableModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to load timetable: $e');
    }
  }

}

