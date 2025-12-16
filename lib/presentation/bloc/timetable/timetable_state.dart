import 'package:equatable/equatable.dart';
import '../../../domain/entities/timetable.dart';

abstract class TimeTableState extends Equatable {
  const TimeTableState();

  @override
  List<Object> get props => [];
}

class TimeTableInitial extends TimeTableState {}

class TimeTableLoading extends TimeTableState {}

class TimeTableLoaded extends TimeTableState {
  final List<TimeTable> timeTable;
  final bool isOnline;

  const TimeTableLoaded(this.timeTable, {this.isOnline = true});

  @override
  List<Object> get props => [timeTable, isOnline];
}

class TimeTableError extends TimeTableState {
  final String message;

  const TimeTableError(this.message);

  @override
  List<Object> get props => [message];
}

