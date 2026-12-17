
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../home/home_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final supabase = Supabase.instance.client;

  late Session? session;
  StreamSubscription<AuthState>? authSubscription;

  @override
  void initState() {
    super.initState();

    session = supabase.auth.currentSession;

    authSubscription = supabase.auth.onAuthStateChange.listen((data) {
      if (!mounted) return;

      setState(() {
        session = data.session;
      });
    });
  }

  @override
  void dispose() {
    authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (session != null) {
      return const HomeScreen();
    }

    return const LoginScreen();
  }
}
