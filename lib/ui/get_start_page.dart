import 'package:footer/footer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/services/firebase_service.dart';
import '../core/injection/injection_container.dart' as di;
import '../domain/repositories/preferences_repository.dart';
import '../presentation/bloc/groups/groups_bloc.dart';
import '../presentation/bloc/groups/groups_event.dart';
import '../presentation/bloc/groups/groups_state.dart';
import '../presentation/bloc/preferences/preferences_bloc.dart';
import '../presentation/bloc/preferences/preferences_event.dart';
import '../presentation/bloc/preferences/preferences_state.dart';
import '../services/notification_services.dart';

class GetStart extends StatelessWidget {
  const GetStart({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
                image: AssetImage("assets/home.png"), fit: BoxFit.cover),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  children: <Widget>[
                    SizedBox(
                      height: 300,
                      child: Stack(
                        children: <Widget>[
                          Positioned(
                            child: Container(
                              margin: const EdgeInsets.only(top: 145),
                              child: Column(
                                children: [
                                  Text(
                                    "WELCOME",
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 40,
                                    ),
                                  ),
                                  Container(
                                    height: 4,
                                    width: 170,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 250),
                    Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Column(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(143, 148, 251, 0.7),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color.fromRGBO(143, 148, 251, .2),
                                  blurRadius: 20,
                                  offset: Offset(0, 10),
                                )
                              ],
                            ),
                            child: const DropdownButtonExample(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Footer(
                backgroundColor: Colors.transparent,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    RichText(
                      text: TextSpan(
                        text: "Created by : ",
                        style: GoogleFonts.quicksand(color: Colors.black54),
                        children: <TextSpan>[
                          TextSpan(
                            text: 'Soufiane Cherkaoui & Loubna Sghir',
                            style: GoogleFonts.quicksand(
                              color: Get.isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '" DEVOWFS203 "',
                      style: GoogleFonts.quicksand(
                        color: Get.isDarkMode ? Colors.white70 : Colors.black87,
                        fontSize: 12,
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error building GetStart widget: $e');
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading app: $e'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // Try to reload
                  Get.offNamed("/");
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
  }
}

class DropdownButtonExample extends StatefulWidget {
  const DropdownButtonExample({super.key});

  @override
  State<DropdownButtonExample> createState() => _DropdownButtonExampleState();
}

class _DropdownButtonExampleState extends State<DropdownButtonExample> {
  String dropdownValue = "INFO201";
  bool _checkedAuth = false;

  @override
  void initState() {
    super.initState();
    // Use post-frame callback to ensure context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        try {
          context.read<GroupsBloc>().add(const FetchGroups());
          // Check if user is already authenticated (has group name)
          _checkAuth();
        } catch (e) {
          debugPrint('Error initializing DropdownButtonExample: $e');
        }
      }
    });
    
    // Initialize notifications
    try {
      final notifyHelper = NotifyHelper();
      notifyHelper.initializeNotification();
      notifyHelper.requestIOSPermissions();
    } catch (e) {
      debugPrint('Error initializing notifications: $e');
    }
  }

  void _checkAuth() async {
    if (!_checkedAuth) {
      _checkedAuth = true;
      context.read<PreferencesBloc>().add(GetGroupName());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PreferencesBloc, PreferencesState>(
      listener: (context, prefState) {
        // Redirect to home if group name exists
        if (prefState is GroupNameLoaded && 
            prefState.groupName != null && 
            prefState.groupName!.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Get.offNamed("/home");
          });
        }
      },
      child: BlocConsumer<GroupsBloc, GroupsState>(
        listener: (context, state) {
          if (state is GroupsError) {
            print(state.message);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
        // Handle initial and loading states
        if (state is GroupsInitial || state is GroupsLoading) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }
        
        // Handle error state
        if (state is GroupsError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 48),
                const SizedBox(height: 16),
                Text(
                  'Error: ${state.message}',
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<GroupsBloc>().add(const FetchGroups());
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        
        // Handle loaded state
        if (state is GroupsLoaded) {
          if (state.groups.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.info_outline, color: Colors.white, size: 48),
                  SizedBox(height: 16),
                  Text(
                    'No groups available',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            );
          }
          
          if (dropdownValue == "INFO201" && state.groups.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  dropdownValue = state.groups.first.name;
                });
              }
            });
          }

          return BlocListener<PreferencesBloc, PreferencesState>(
            listener: (context, prefState) {
              if (prefState is PreferencesSaved) {
                Get.offNamed("/home");
              }
            },
            child: DropdownButton<String>(
              value: dropdownValue,
              dropdownColor: const Color.fromRGBO(143, 148, 251, 1),
              icon: const Icon(
                Icons.arrow_drop_down_circle_rounded,
                color: Colors.white70,
              ),
              elevation: 16,
              underline: Container(
                height: 4,
                color: Colors.white70,
              ),
              onChanged: (String? value) async {
                if (value != null) {
                  setState(() {
                    dropdownValue = value;
                  });

                  // Save group name
                  context.read<PreferencesBloc>().add(SaveGroupName(value));

                  // Subscribe to notification topic if needed
                  final preferencesRepo = di.sl<PreferencesRepository>();
                  final topicResult = await preferencesRepo.getNotificationTopic();
                  topicResult.fold(
                    (failure) => null,
                    (topic) async {
                      if (topic == null) {
                        await preferencesRepo.saveNotificationTopic(value);
                        await FirebaseService.subscribeToTopic(value);
                      }
                    },
                  );
                }
              },
              items: state.groups.map((group) {
                return DropdownMenuItem<String>(
                  value: group.name,
                  child: Center(
                    child: Text(
                      group.name,
                      style: GoogleFonts.poppins(
                        textStyle: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                );
              }).toList(),
              hint: const Text("Groupe Name"),
            ),
          );
        }
        
        // Fallback for any other state
        return const Center(
          child: CircularProgressIndicator(color: Colors.white),
        );
      },
    ),
    );
  }
}
