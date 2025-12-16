import 'dart:convert';
import '../../domain/entities/timetable.dart';

class TimeTableModel extends TimeTable {
  const TimeTableModel({
    required super.id,
    required super.jour,
    required super.prof,
    required super.nums,
    super.tempuratureAvg,
    super.tempuratureIcon,
    required super.etat,
  });

  factory TimeTableModel.fromJson(Map<String, dynamic> json) => TimeTableModel(
        id: json["id"],
        jour: json["jour"],
        prof: json["prof"],
        nums: json["nums"],
        tempuratureAvg: json["tempuratureAvg"],
        tempuratureIcon: json["tempuratureIcon"],
        etat: json["etat"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "jour": jour,
        "prof": prof,
        "nums": nums,
        "tempuratureAvg": tempuratureAvg,
        "tempuratureIcon": tempuratureIcon,
        "etat": etat,
      };

  static List<TimeTableModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => TimeTableModel.fromJson(json)).toList();
  }
}

TimeTableModel timeTableFromJson(String str) =>
    TimeTableModel.fromJson(json.decode(str));

String timeTableToJson(TimeTableModel data) => json.encode(data.toJson());

