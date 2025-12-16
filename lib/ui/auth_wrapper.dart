import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import '../presentation/bloc/auth/auth_bloc.dart';
import '../presentation/bloc/auth/auth_state.dart';
import 'login_page.dart';
import 'get_start_page.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading || state is AuthInitial) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Get.isDarkMode ? Colors.white : Colors.blue,
              ),
            ),
          );
        } else if (state is Authenticated) {
          return const GetStart();
        } else {
          return const LoginPage();
        }
      },
    );
  }
}
