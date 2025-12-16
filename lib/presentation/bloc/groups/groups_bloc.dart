import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_groups_list.dart';
import '../../../core/usecases/usecase.dart';
import 'groups_event.dart';
import 'groups_state.dart';

class GroupsBloc extends Bloc<GroupsEvent, GroupsState> {
  final GetGroupsList getGroupsList;

  GroupsBloc({required this.getGroupsList}) : super(GroupsInitial()) {
    on<FetchGroups>(_onFetchGroups);
  }

  Future<void> _onFetchGroups(
    FetchGroups event,
    Emitter<GroupsState> emit,
  ) async {
    emit(GroupsLoading());

    final result = await getGroupsList( NoParams());

    result.fold(
      (failure) => emit(GroupsError(failure.toString())),
      (groups) => emit(GroupsLoaded(groups)),
    );
  }
}

