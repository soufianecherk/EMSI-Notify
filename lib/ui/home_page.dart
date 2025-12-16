import 'dart:io' show Platform;
import 'package:auto_size_text/auto_size_text.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/services/firebase_service.dart';
import '../core/injection/injection_container.dart' as di;
import '../domain/entities/timetable.dart';
import '../domain/repositories/preferences_repository.dart';
import '../presentation/bloc/timetable/timetable_bloc.dart';
import '../presentation/bloc/timetable/timetable_event.dart';
import '../presentation/bloc/timetable/timetable_state.dart';
import '../presentation/bloc/preferences/preferences_bloc.dart';
import '../presentation/bloc/preferences/preferences_event.dart';
import '../presentation/bloc/preferences/preferences_state.dart';
import '../presentation/bloc/auth/auth_bloc.dart';
import '../presentation/bloc/auth/auth_event.dart';
import '../services/notification_services.dart';
import '../services/theme_services.dart';
import '../shared/theme.dart';
import 'package:upgrader/upgrader.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return _HomePageWidget();
  }
}

class _HomePageWidget extends StatefulWidget {
  @override
  State<_HomePageWidget> createState() => _HomePageWidgetState();
}

class _HomePageWidgetState extends State<_HomePageWidget> {
  bool _initialized = false;
  String? _storedGroupName;
  String? _storedLastUpdate;

  @override
  void initState() {
    super.initState();
    print('🔵 [HOME_PAGE] initState called');
    _initializeData();
    _initializeNotifications();
  }

  void _initializeData() {
    print('🔵 [HOME_PAGE] _initializeData called, _initialized: $_initialized');
    // Load preferences immediately
    context.read<PreferencesBloc>().add(GetGroupName());
    context.read<PreferencesBloc>().add(GetLastUpdate());
    print('🔵 [HOME_PAGE] Dispatched GetGroupName and GetLastUpdate events');
  }

  void _initializeNotifications() {
    final notifyHelper = NotifyHelper();
    notifyHelper.initializeNotification();
    notifyHelper.requestIOSPermissions();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PreferencesBloc, PreferencesState>(
      listener: (context, state) {
        print('🟢 [HOME_PAGE] PreferencesBloc listener - State type: ${state.runtimeType}');
        if (state is GroupNameLoaded) {
          print('🟢 [HOME_PAGE] GroupNameLoaded - groupName: ${state.groupName}, _initialized: $_initialized');
          _storedGroupName = state.groupName;
        }
        if (state is LastUpdateLoaded) {
          print('🟢 [HOME_PAGE] LastUpdateLoaded - lastUpdate: ${state.lastUpdate}');
          _storedLastUpdate = state.lastUpdate;
        }
        if (!_initialized && state is GroupNameLoaded && state.groupName != null && state.groupName!.isNotEmpty) {
          print('🟢 [HOME_PAGE] Dispatching FetchTimeTable from listener with groupName: ${state.groupName}');
          _initialized = true;
          context.read<TimeTableBloc>().add(FetchTimeTable(state.groupName!));
          _checkNotifications(context, state.groupName!);
        }
      },
      child: BlocBuilder<TimeTableBloc, TimeTableState>(
        builder: (context, timetableState) {
          print('🟡 [HOME_PAGE] TimeTableBloc builder - State type: ${timetableState.runtimeType}');
          return BlocBuilder<PreferencesBloc, PreferencesState>(
            builder: (context, preferencesState) {
              print('🟡 [HOME_PAGE] PreferencesBloc builder - State type: ${preferencesState.runtimeType}, _initialized: $_initialized');
              // Get group name and last update
              String? groupName;
              String? lastUpdate;
              bool isOnline = true;

              // Use stored values if available, otherwise try to get from current state
              groupName = _storedGroupName ?? (preferencesState is GroupNameLoaded ? preferencesState.groupName : null);
              lastUpdate = _storedLastUpdate ?? (preferencesState is LastUpdateLoaded ? preferencesState.lastUpdate : null);
              print('🟡 [HOME_PAGE] Using stored groupName: $_storedGroupName, lastUpdate: $_storedLastUpdate');
              print('🟡 [HOME_PAGE] Current groupName: $groupName, lastUpdate: $lastUpdate');
              
              if (preferencesState is GroupNameLoaded && _storedGroupName != preferencesState.groupName) {
                _storedGroupName = preferencesState.groupName;
                groupName = preferencesState.groupName;
                print('🟡 [HOME_PAGE] GroupNameLoaded in builder - groupName: $groupName');
                // Ensure we fetch timetable if we have groupName but TimeTable is still initial
                if (!_initialized && groupName != null && groupName.isNotEmpty && timetableState is TimeTableInitial) {
                  print('🟡 [HOME_PAGE] Condition met: Will dispatch FetchTimeTable from builder');
                  final nameToFetch = groupName;
                  _initialized = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    print('🟡 [HOME_PAGE] PostFrameCallback: Dispatching FetchTimeTable with groupName: $nameToFetch');
                    context.read<TimeTableBloc>().add(FetchTimeTable(nameToFetch));
                    _checkNotifications(context, nameToFetch);
                  });
                } else {
                  print('🟡 [HOME_PAGE] Condition NOT met - _initialized: $_initialized, groupName: $groupName, timetableState: ${timetableState.runtimeType}');
                }
              } else if (!_initialized && preferencesState is PreferencesInitial && _storedGroupName == null) {
                print('🟡 [HOME_PAGE] PreferencesInitial state, triggering GetGroupName');
                // Trigger loading if not initialized
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  context.read<PreferencesBloc>().add(GetGroupName());
                });
              }
              
              if (preferencesState is LastUpdateLoaded && _storedLastUpdate != preferencesState.lastUpdate) {
                _storedLastUpdate = preferencesState.lastUpdate;
                lastUpdate = preferencesState.lastUpdate;
              }
              
              if (timetableState is TimeTableLoaded) {
                isOnline = timetableState.isOnline;
              }

              return Scaffold(
                backgroundColor: context.theme.backgroundColor,
                appBar: _buildAppBar(context, groupName, lastUpdate, isOnline),
                body: BlocListener<TimeTableBloc, TimeTableState>(
                  listener: (context, state) {
                    print('🔴 [HOME_PAGE] TimeTableBloc listener - State type: ${state.runtimeType}');
                    if (state is TimeTableError) {
                      print('🔴 [HOME_PAGE] TimeTableError: ${state.message}');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.message)),
                      );
                    } else if (state is TimeTableLoaded) {
                      print('🔴 [HOME_PAGE] TimeTableLoaded in listener - ${state.timeTable.length} entries');
                    } else if (state is TimeTableLoading) {
                      print('🔴 [HOME_PAGE] TimeTableLoading in listener');
                    }
                  },
                  child: UpgradeAlert(
                    upgrader: Upgrader(
                      showIgnore: false,
                      showLater: false,
                      dialogStyle: Platform.isAndroid
                          ? UpgradeDialogStyle.material
                          : UpgradeDialogStyle.cupertino,
                    ),
                    child: _buildBody(context, timetableState),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _checkNotifications(BuildContext context, String groupName) async {
    final preferencesRepo = di.sl<PreferencesRepository>();
    final topicResult = await preferencesRepo.getNotificationTopic();

    topicResult.fold(
      (failure) => null,
      (topic) async {
        if (topic == null) {
          await preferencesRepo.saveNotificationTopic(groupName);
          await FirebaseService.subscribeToTopic(groupName);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                elevation: 0,
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.transparent,
                content: AwesomeSnackbarContent(
                  title: 'Help!',
                  message:
                      'This group will set the group receiving notifications, it can be changed in the settings!',
                  contentType: ContentType.help,
                ),
              ),
            );
          }
        }
      },
    );
  }

  Widget _buildBody(BuildContext context, TimeTableState state) {
    print('🔴 [HOME_PAGE] _buildBody called - State type: ${state.runtimeType}');
    if (state is TimeTableLoaded) {
      print('🔴 [HOME_PAGE] TimeTableLoaded - times count: ${state.timeTable.length}');
      final times = state.timeTable;
      if (times.isEmpty) {
        print('🔴 [HOME_PAGE] TimeTable is empty, showing loading indicator');
        return Center(
          child: Platform.isAndroid
              ? const CircularProgressIndicator(color: bluishClr)
              : const CupertinoActivityIndicator(),
        );
      }

      // Use stored groupName instead of reading from bloc state
      final groupName = _storedGroupName;
      print('🔴 [HOME_PAGE] Using stored groupName: $groupName');

      if (groupName == null || groupName.isEmpty) {
        print('🔴 [HOME_PAGE] GroupName is null or empty, showing loading indicator');
        return Center(
          child: Platform.isAndroid
              ? const CircularProgressIndicator(color: bluishClr)
              : const CupertinoActivityIndicator(),
        );
      }

      double contexHeight = MediaQuery.of(context).size.height;
      double highval = 0;
      if (contexHeight > 600 && contexHeight < 900) {
        highval = 8.0;
      } else if (contexHeight > 900) {
        highval = 15;
      } else if (contexHeight < 600) {
        highval = 0;
      }

      List<String> allDays = [
        "Monday",
        "Tuesday",
        "Wednesday",
        "Thursday",
        "Friday",
        "Saturday"
      ];

      return RefreshIndicator(
        color: bluishClr,
        onRefresh: () async {
          if (groupName.isNotEmpty) {
            context.read<TimeTableBloc>().add(RefreshTimeTable(groupName));
            await Future.delayed(const Duration(milliseconds: 100));
          }
        },
        child: ListView(
          children: [
            const SizedBox(height: 3),
            _buildTimeHeaders(context, contexHeight),
            ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: allDays.length,
              shrinkWrap: true,
              itemBuilder: (context, index) {
                return AnimationConfiguration.staggeredList(
                  position: index,
                  child: Padding(
                    padding: EdgeInsets.all(highval),
                    child: _buildDayRow(
                      context,
                      allDays[index],
                      times,
                      contexHeight,
                      state.isOnline,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      );
    } else if (state is TimeTableLoading) {
      print('🔴 [HOME_PAGE] TimeTableLoading state, showing loading indicator');
      return Center(
        child: Platform.isAndroid
            ? const CircularProgressIndicator(color: bluishClr)
            : const CupertinoActivityIndicator(),
      );
    } else {
      print('🔴 [HOME_PAGE] Other state (${state.runtimeType}), showing loading indicator');
      return Center(
        child: Platform.isAndroid
            ? const CircularProgressIndicator(color: bluishClr)
            : const CupertinoActivityIndicator(),
      );
    }
  }

  Widget _buildTimeHeaders(BuildContext context, double height) {
    return Row(
      children: [
        const SizedBox(width: 10),
        _buildTimeHeader("08:30", context, height),
        _buildTimeHeader("11:00", context, height),
        _buildTimeHeader("13:30", context, height),
        _buildTimeHeader("16:00", context, height),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _buildTimeHeader(String time, BuildContext context, double height) {
    return Flexible(
      flex: 1,
      fit: FlexFit.tight,
      child: Container(
        margin: const EdgeInsets.only(left: 5, right: 5),
        height: height * 0.04,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white),
          borderRadius: BorderRadius.circular(4),
          color: Get.isDarkMode ? secBlackmode : pinkClr,
        ),
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(5.0),
            child: AutoSizeText(
              time,
              maxLines: 1,
              style: GoogleFonts.poppins(
                textStyle: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDayRow(
    BuildContext context,
    String day,
    List<TimeTable> times,
    double height,
    bool isOnline,
  ) {
    final dayTimes = times.where((t) => t.jour == day).toList();

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 6, left: 20),
          child: Row(
            children: [
              RichText(
                text: TextSpan(
                  text: day,
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      fontSize: 20,
                      color: Get.isDarkMode ? secBlackmode : bluishClr,
                    ),
                  ),
                  children: [
                    for (var time in dayTimes)
                      if (time.tempuratureAvg != null &&
                          time.tempuratureAvg!.isNotEmpty)
                        TextSpan(
                          text: "  ${time.tempuratureAvg}°C ",
                          style: GoogleFonts.quicksand(
                            color: Get.isDarkMode ? Colors.grey : Colors.black38,
                            fontSize: 15,
                          ),
                        ),
                  ],
                ),
              ),
              for (var time in dayTimes)
                if (time.tempuratureIcon != null &&
                    time.tempuratureIcon!.isNotEmpty &&
                    isOnline)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7.0),
                    child: Image.network(
                      time.tempuratureIcon!,
                      width: 25,
                      height: 25,
                    ),
                  ),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var time in dayTimes)
              Flexible(
                flex: 1,
                fit: FlexFit.tight,
                child: _buildTimeSlot(context, time, height),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildTimeSlot(
    BuildContext context,
    TimeTable time,
    double height,
  ) {
    return Container(
      margin: const EdgeInsets.only(left: 5, right: 5),
      height: height * 0.08,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: time.nums == "Free"
                ? Colors.white.withOpacity(0)
                : Get.isDarkMode
                    ? Colors.black
                    : Colors.grey.shade700,
            offset: const Offset(1, 2),
            blurRadius: 4,
          ),
          BoxShadow(
            color: time.nums == "Free"
                ? Colors.white.withOpacity(0)
                : Get.isDarkMode
                    ? Colors.black
                    : Colors.grey.shade700,
            offset: const Offset(0, -1),
            blurRadius: 4,
          ),
        ],
        border: Border.all(
          color: Get.isDarkMode
              ? Colors.white
              : time.nums == "Free"
                  ? bluishClr
                  : Colors.white,
        ),
        borderRadius: BorderRadius.circular(7),
        color: time.etat == "Absent"
            ? yellowClr
            : time.etat == "dist"
                ? adistanceClr
                : time.nums == "Free"
                    ? Colors.white.withOpacity(0)
                    : bluishClr,
      ),
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(5.0),
          child: _buildTimeSlotContent(time),
        ),
      ),
    );
  }

  Widget _buildTimeSlotContent(TimeTable time) {
    if (time.etat == "dist") {
      return Column(
        children: [
          Text(
            "A distance",
            maxLines: 1,
            style: GoogleFonts.poppins(
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          Text(
            time.prof,
            maxLines: 1,
            style: GoogleFonts.poppins(
              textStyle: const TextStyle(
                fontSize: 10,
                color: Colors.white,
              ),
            ),
          ),
        ],
      );
    } else if (time.etat == "Absent") {
      return Column(
        children: [
          AutoSizeText(
            " Absent ",
            maxLines: 1,
            style: GoogleFonts.poppins(
              textStyle: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: absentText,
              ),
            ),
          ),
          Text(
            time.prof,
            style: GoogleFonts.poppins(
              textStyle: TextStyle(
                fontSize: 10,
                color: absentText,
              ),
            ),
          ),
        ],
      );
    } else if (time.etat != "dist" &&
        time.etat != "Absent" &&
        time.nums != "Free") {
      return Column(
        children: [
          const SizedBox(height: 5),
          Text(
            time.etat,
            maxLines: 1,
            style: GoogleFonts.poppins(
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          Text(
            time.prof,
            maxLines: 1,
            style: GoogleFonts.poppins(
              textStyle: const TextStyle(
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 5),
        ],
      );
    } else {
      return AutoSizeText(
        time.nums,
        maxLines: 1,
        style: GoogleFonts.poppins(
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.transparent,
          ),
        ),
      );
    }
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    String? groupName,
    String? lastUpdate,
    bool isOnline,
  ) {
    return AppBar(
      elevation: 0,
      backgroundColor: context.theme.backgroundColor,
      leading: GestureDetector(
        onTap: () {
          ThemeService().switchTheme();
        },
        child: Icon(
          Get.isDarkMode ? Icons.sunny : Icons.nightlight_round,
          color: Get.isDarkMode ? secBlackmode : pinkClr,
          size: 25,
        ),
      ),
      title: Column(
        children: [
          Text(
            groupName ?? "",
            style: GoogleFonts.poppins(
              color: Get.isDarkMode ? Colors.white : bluishClr,
            ),
          ),
          if (!isOnline && lastUpdate != null)
            Text(
              "Last Update: $lastUpdate",
              style: GoogleFonts.quicksand(
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: offlineClr,
                ),
              ),
            ),
        ],
      ),
      centerTitle: true,
      actions: [
        if (isOnline)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: PopupMenuButton(
              iconSize: 30,
              color: Get.isDarkMode ? secBlackmode : Colors.white,
              icon: Icon(
                Icons.more_horiz_outlined,
                color: Get.isDarkMode ? secBlackmode : pinkClr,
              ),
              itemBuilder: (context) => <PopupMenuEntry<dynamic>>[ // <--- Add type here
                PopupMenuItem(
                  onTap: () async {
                    context.read<PreferencesBloc>().add(RemoveGroupName());
                    Future.delayed(const Duration(milliseconds: 100), () {
                      Get.offNamed("/getstart");
                    });
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Change Groupe "),
                      Icon(
                        Icons.change_circle_outlined,
                        color: Get.isDarkMode ? Colors.white : pinkClr,
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  onTap: () async {
                    if (groupName != null) {
                      await _setAsDefaultNotificationTopic(context, groupName!); // Added null check hint
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Set as default "),
                      Icon(
                        Icons.notifications_active_outlined,
                        color: Get.isDarkMode ? Colors.white : pinkClr,
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(), // This caused the inference issue
                PopupMenuItem(
                  onTap: () async {
                    context.read<AuthBloc>().add(SignOutRequested());
                    Future.delayed(const Duration(milliseconds: 100), () {
                      Get.offAllNamed("/");
                    });
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Sign Out "),
                      Icon(
                        Icons.logout,
                        color: Get.isDarkMode ? Colors.white : pinkClr,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _setAsDefaultNotificationTopic(
    BuildContext context,
    String groupName,
  ) async {
    final preferencesRepo = di.sl<PreferencesRepository>();
    final currentTopicResult = await preferencesRepo.getNotificationTopic();

    await currentTopicResult.fold(
      (failure) => null,
      (currentTopic) async {
        if (currentTopic != null && currentTopic != groupName) {
          await FirebaseService.unsubscribeFromTopic(currentTopic);
        }
        await preferencesRepo.saveNotificationTopic(groupName);
        await FirebaseService.subscribeToTopic(groupName);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              elevation: 0,
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.transparent,
              content: AwesomeSnackbarContent(
                title: 'Success!',
                message: 'Settings have been changed successfully!',
                contentType: ContentType.success,
              ),
            ),
          );
        }
      },
    );
  }
}
