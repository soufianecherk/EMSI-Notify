import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/injection/injection_container.dart' as di;
import 'core/services/firebase_service.dart';
import 'domain/repositories/preferences_repository.dart';
import 'presentation/bloc/timetable/timetable_bloc.dart';
import 'presentation/bloc/groups/groups_bloc.dart';
import 'presentation/bloc/preferences/preferences_bloc.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/auth/auth_event.dart';
import 'services/theme_services.dart';
import 'shared/theme.dart';
import 'ui/get_start_page.dart';
import 'ui/home_page.dart';
import 'ui/login_page.dart';
import 'ui/auth_wrapper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await FirebaseService.initialize();
  await FirebaseService.requestPermission();

  // Initialize GetStorage for theme
  await GetStorage.init();

  // Initialize SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();

  // Initialize dependency injection
  await di.init();
  await di.registerSharedPreferences(sharedPreferences);

  // Subscribe to notification topic if exists
  final preferencesRepo = di.sl<PreferencesRepository>();
  final notificationTopicResult = await preferencesRepo.getNotificationTopic();
  notificationTopicResult.fold(
    (failure) => null,
    (topic) {
      if (topic != null) {
        FirebaseService.subscribeToTopic(topic);
      }
    },
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthBloc(
            signInWithEmail: di.sl(),
            signUpWithEmail: di.sl(),
            signInWithGoogle: di.sl(),
            signOut: di.sl(),
            getCurrentUser: di.sl(),
            authRepository: di.sl(),
          )..add(CheckAuthStatus()),
        ),
        BlocProvider(
          create: (_) => TimeTableBloc(
            getTimeTable: di.sl(),
            connectionChecker: di.sl(),
            preferencesRepository: di.sl(),
          ),
        ),
        BlocProvider(
          create: (_) => GroupsBloc(
            getGroupsList: di.sl(),
          ),
        ),
        BlocProvider(
          create: (_) => PreferencesBloc(
            preferencesRepository: di.sl(),
          ),
        ),
      ],
      child: OverlaySupport.global(
        child: GetMaterialApp(
          title: 'NTIC Notify',
          debugShowCheckedModeBanner: false,
          theme: Themes.dark,
          darkTheme: Themes.light,
          themeMode: ThemeService().theme,
          initialRoute: "/",
          getPages: [
            GetPage(
              name: "/",
              page: () => const AuthWrapper(),
            ),
            GetPage(
              name: "/login",
              page: () => const LoginPage(),
            ),
            GetPage(
              name: "/home",
              page: () => const HomePage(),
            ),
            GetPage(
              name: "/getstart",
              page: () => const GetStart(),
            ),
          ],
          builder: (context, child) {
            // Add error handling to catch any widget errors
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
              child: child ?? const SizedBox(),
            );
          },
        ),
      ),
    );
  }
}
