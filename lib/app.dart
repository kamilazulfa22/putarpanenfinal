
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/auth_gate.dart';

class PutarPanenApp extends StatelessWidget {
  const PutarPanenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PutarPanen',
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}
