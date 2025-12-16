import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:intl/intl.dart';
import '../../../domain/usecases/get_timetable.dart';
import '../../../domain/repositories/preferences_repository.dart';
import 'timetable_event.dart';
import 'timetable_state.dart';

class TimeTableBloc extends Bloc<TimeTableEvent, TimeTableState> {
  final GetTimeTable getTimeTable;
  final InternetConnectionChecker connectionChecker;
  final PreferencesRepository preferencesRepository;

  TimeTableBloc({
    required this.getTimeTable,
    required this.connectionChecker,
    required this.preferencesRepository,
  }) : super(TimeTableInitial()) {
    on<FetchTimeTable>(_onFetchTimeTable);
    on<RefreshTimeTable>(_onRefreshTimeTable);
  }

  Future<void> _onFetchTimeTable(
    FetchTimeTable event,
    Emitter<TimeTableState> emit,
  ) async {
    print('🟣 [TIMETABLE_BLOC] _onFetchTimeTable called with groupName: ${event.groupName}');
    emit(TimeTableLoading());
    print('🟣 [TIMETABLE_BLOC] Emitted TimeTableLoading');

    final hasConnection = await connectionChecker.hasConnection;
    print('🟣 [TIMETABLE_BLOC] Connection check: $hasConnection');

    final result = await getTimeTable(event.groupName);
    print('🟣 [TIMETABLE_BLOC] getTimeTable result received');

    result.fold(
      (failure) {
        print('🟣 [TIMETABLE_BLOC] Error: ${failure.toString()}');
        emit(TimeTableError(failure.toString()));
      },
      (timeTable) {
        print('🟣 [TIMETABLE_BLOC] Success: Got ${timeTable.length} timetable entries');
        // Handle async save operation separately
        if (hasConnection) {
          final now = DateFormat('dd/MM kk:mm a').format(DateTime.now());
          preferencesRepository.saveLastUpdate(now);
        }
        emit(TimeTableLoaded(timeTable, isOnline: hasConnection));
        print('🟣 [TIMETABLE_BLOC] Emitted TimeTableLoaded with ${timeTable.length} entries, isOnline: $hasConnection');
      },
    );
  }

  Future<void> _onRefreshTimeTable(
    RefreshTimeTable event,
    Emitter<TimeTableState> emit,
  ) async {
    final hasConnection = await connectionChecker.hasConnection;

    final result = await getTimeTable(event.groupName);

    result.fold(
      (failure) {
        emit(TimeTableError(failure.toString()));
      },
      (timeTable) {
        if (hasConnection) {
          final now = DateFormat('dd/MM kk:mm a').format(DateTime.now());
          preferencesRepository.saveLastUpdate(now);
        }
        emit(TimeTableLoaded(timeTable, isOnline: hasConnection));
      },
    );
  }
}

