import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/preferences_repository.dart';
import 'preferences_event.dart';
import 'preferences_state.dart';

class PreferencesBloc extends Bloc<PreferencesEvent, PreferencesState> {
  final PreferencesRepository preferencesRepository;

  PreferencesBloc({required this.preferencesRepository})
      : super(PreferencesInitial()) {
    on<GetGroupName>(_onGetGroupName);
    on<SaveGroupName>(_onSaveGroupName);
    on<RemoveGroupName>(_onRemoveGroupName);
    on<GetNotificationTopic>(_onGetNotificationTopic);
    on<SaveNotificationTopic>(_onSaveNotificationTopic);
    on<GetLastUpdate>(_onGetLastUpdate);
  }

  Future<void> _onGetGroupName(
    GetGroupName event,
    Emitter<PreferencesState> emit,
  ) async {
    print('🟠 [PREFERENCES_BLOC] _onGetGroupName called');
    emit(PreferencesLoading());
    print('🟠 [PREFERENCES_BLOC] Emitted PreferencesLoading');

    final result = await preferencesRepository.getGroupName();
    print('🟠 [PREFERENCES_BLOC] getGroupName result received');

    result.fold(
      (failure) {
        print('🟠 [PREFERENCES_BLOC] Error: ${failure.toString()}');
        emit(PreferencesError(failure.toString()));
      },
      (groupName) {
        print('🟠 [PREFERENCES_BLOC] Success: groupName = $groupName');
        emit(GroupNameLoaded(groupName));
        print('🟠 [PREFERENCES_BLOC] Emitted GroupNameLoaded with groupName: $groupName');
      },
    );
  }

  Future<void> _onSaveGroupName(
    SaveGroupName event,
    Emitter<PreferencesState> emit,
  ) async {
    emit(PreferencesLoading());

    final result = await preferencesRepository.saveGroupName(event.groupName);

    result.fold(
      (failure) => emit(PreferencesError(failure.toString())),
      (_) => emit(PreferencesSaved()),
    );
  }

  Future<void> _onRemoveGroupName(
    RemoveGroupName event,
    Emitter<PreferencesState> emit,
  ) async {
    emit(PreferencesLoading());

    final result = await preferencesRepository.removeGroupName();

    result.fold(
      (failure) => emit(PreferencesError(failure.toString())),
      (_) => emit(PreferencesSaved()),
    );
  }

  Future<void> _onGetNotificationTopic(
    GetNotificationTopic event,
    Emitter<PreferencesState> emit,
  ) async {
    emit(PreferencesLoading());

    final result = await preferencesRepository.getNotificationTopic();

    result.fold(
      (failure) => emit(PreferencesError(failure.toString())),
      (topic) => emit(NotificationTopicLoaded(topic)),
    );
  }

  Future<void> _onSaveNotificationTopic(
    SaveNotificationTopic event,
    Emitter<PreferencesState> emit,
  ) async {
    emit(PreferencesLoading());

    final result = await preferencesRepository.saveNotificationTopic(event.topic);

    result.fold(
      (failure) => emit(PreferencesError(failure.toString())),
      (_) => emit(PreferencesSaved()),
    );
  }

  Future<void> _onGetLastUpdate(
    GetLastUpdate event,
    Emitter<PreferencesState> emit,
  ) async {
    emit(PreferencesLoading());

    final result = await preferencesRepository.getLastUpdate();

    result.fold(
      (failure) => emit(PreferencesError(failure.toString())),
      (lastUpdate) => emit(LastUpdateLoaded(lastUpdate)),
    );
  }
}

