import 'package:flutter/material.dart';

import 'package:task_manager/screens/home.dart';
import 'package:task_manager/screens/login_screen.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().userStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (snapshot.hasData) {
          return HomePage(title: 'My Tasks', userId: snapshot.data!.uid);
        } else {
          return LoginScreen();
        }
      },
    );
  }
}
