import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../models/group_model.dart';

abstract class GroupRemoteDataSource {
  Future<List<GroupModel>> getGroupsList();
}

class GroupRemoteDataSourceImpl implements GroupRemoteDataSource {
  final http.Client client;

  GroupRemoteDataSourceImpl({required this.client});

  @override
  Future<List<GroupModel>> getGroupsList() async {
    try {
      final querySnapshot =
      await FirebaseFirestore.instance.collection('Groups').get();

      return querySnapshot.docs
          .map((doc) => GroupModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to load groups list: $e');
    }
  }
}

