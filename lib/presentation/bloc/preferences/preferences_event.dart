import 'package:equatable/equatable.dart';

abstract class PreferencesEvent extends Equatable {
  const PreferencesEvent();

  @override
  List<Object> get props => [];
}

class GetGroupName extends PreferencesEvent {}

class SaveGroupName extends PreferencesEvent {
  final String groupName;

  const SaveGroupName(this.groupName);

  @override
  List<Object> get props => [groupName];
}

class RemoveGroupName extends PreferencesEvent {}

class GetNotificationTopic extends PreferencesEvent {}

class SaveNotificationTopic extends PreferencesEvent {
  final String topic;

  const SaveNotificationTopic(this.topic);

  @override
  List<Object> get props => [topic];
}

class GetLastUpdate extends PreferencesEvent {}

