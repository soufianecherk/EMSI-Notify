import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import '../../data/datasources/timetable_local_datasource.dart';
import '../../data/datasources/timetable_remote_datasource.dart';
import '../../data/datasources/group_remote_datasource.dart';
import '../../data/datasources/preferences_local_datasource.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/timetable_repository_impl.dart';
import '../../data/repositories/group_repository_impl.dart';
import '../../data/repositories/preferences_repository_impl.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/timetable_repository.dart';
import '../../domain/repositories/group_repository.dart';
import '../../domain/repositories/preferences_repository.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_timetable.dart';
import '../../domain/usecases/get_groups_list.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import '../../domain/usecases/sign_up_with_email.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/get_current_user.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Features - BLoC
  // (Will be registered in presentation layer)

  // Use cases
  sl.registerLazySingleton(() => GetTimeTable(sl()));
  sl.registerLazySingleton(() => GetGroupsList(sl()));
  sl.registerLazySingleton(() => SignInWithEmail(sl()));
  sl.registerLazySingleton(() => SignUpWithEmail(sl()));
  sl.registerLazySingleton(() => SignInWithGoogle(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));

  // Repository
  sl.registerLazySingleton<TimeTableRepository>(
    () => TimeTableRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      connectionChecker: sl(),
    ),
  );
  sl.registerLazySingleton<GroupRepository>(
    () => GroupRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<PreferencesRepository>(
    () => PreferencesRepositoryImpl(localDataSource: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<TimeTableRemoteDataSource>(
    () => TimeTableRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<TimeTableLocalDataSource>(
    () => TimeTableLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<GroupRemoteDataSource>(
    () => GroupRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<PreferencesLocalDataSource>(
    () => PreferencesLocalDataSourceImpl(sharedPreferences: sl()),
  );
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      firebaseAuth: sl(),
      googleSignIn: sl(),
    ),
  );

  // Core
  sl.registerLazySingleton(() => http.Client());
  sl.registerLazySingleton(() => InternetConnectionChecker());
  sl.registerLazySingleton(() => firebase_auth.FirebaseAuth.instance);
  sl.registerLazySingleton(() => GoogleSignIn());
}

Future<void> registerSharedPreferences(SharedPreferences sharedPreferences) async {
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
}

