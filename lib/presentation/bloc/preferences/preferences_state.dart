import 'package:equatable/equatable.dart';

abstract class PreferencesState extends Equatable {
  const PreferencesState();

  @override
  List<Object?> get props => [];
}

class PreferencesInitial extends PreferencesState {}

class PreferencesLoading extends PreferencesState {}

class GroupNameLoaded extends PreferencesState {
  final String? groupName;

  const GroupNameLoaded(this.groupName);

  @override
  List<Object?> get props => [groupName];
}

class NotificationTopicLoaded extends PreferencesState {
  final String? topic;

  const NotificationTopicLoaded(this.topic);

  @override
  List<Object?> get props => [topic];
}

class LastUpdateLoaded extends PreferencesState {
  final String? lastUpdate;

  const LastUpdateLoaded(this.lastUpdate);

  @override
  List<Object?> get props => [lastUpdate];
}

class PreferencesSaved extends PreferencesState {}

class PreferencesError extends PreferencesState {
  final String message;

  const PreferencesError(this.message);

  @override
  List<Object> get props => [message];
}

