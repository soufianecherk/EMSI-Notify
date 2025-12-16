import 'package:equatable/equatable.dart';

class TimeTable extends Equatable {
  final int id;
  final String jour;
  final String prof;
  final String nums;
  final String? tempuratureAvg;
  final String? tempuratureIcon;
  final String etat;

  const TimeTable({
    required this.id,
    required this.jour,
    required this.prof,
    required this.nums,
    this.tempuratureAvg,
    this.tempuratureIcon,
    required this.etat,
  });

  @override
  List<Object?> get props => [id, jour, prof, nums, tempuratureAvg, tempuratureIcon, etat];
}

