import 'package:equatable/equatable.dart';

abstract class TimeTableEvent extends Equatable {
  const TimeTableEvent();

  @override
  List<Object> get props => [];
}

class FetchTimeTable extends TimeTableEvent {
  final String groupName;

  const FetchTimeTable(this.groupName);

  @override
  List<Object> get props => [groupName];
}

class RefreshTimeTable extends TimeTableEvent {
  final String groupName;

  const RefreshTimeTable(this.groupName);

  @override
  List<Object> get props => [groupName];
}

