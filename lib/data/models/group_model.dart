import 'dart:convert';
import '../../domain/entities/group.dart';

class GroupModel extends Group {
  const GroupModel({
    required super.id,
    required super.name,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) => GroupModel(
        id: json["id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };

  static List<GroupModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => GroupModel.fromJson(json)).toList();
  }
}

GroupModel groupFromJson(String str) => GroupModel.fromJson(json.decode(str));

String groupToJson(GroupModel data) => json.encode(data.toJson());

