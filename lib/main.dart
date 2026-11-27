import 'package:flutter/material.dart';
import 'package:flutter_application_1/auth/cubit/auth_cubit.dart';
import 'package:flutter_application_1/auth/data/service/auth_repo.dart';
import 'package:flutter_application_1/auth/data/service/auth_service.dart';
import 'package:flutter_application_1/auth/data/service/dio_client.dart';
import 'package:flutter_application_1/login.dart';
import 'package:flutter_application_1/profile_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> main() async {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthCubit _authCubit;
  @override
  void initState() {
    super.initState();
    _authCubit = AuthCubit(
      authRepo: AuthRepo(authService: AuthService(dioClient: DioClient())),
    );
  }


  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _authCubit,
      child: MaterialApp(
        title: 'Flutter Demo',
        routes: {
          Login.id: (context) => const Login(),
          ProfileScreen.id: (context) => const ProfileScreen(),
        },
        initialRoute: Login.id,
      ),
    );
  }
}
