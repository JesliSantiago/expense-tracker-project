import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isLoggedIn = await AuthService.restoreSession();
  runApp(ExpenseTrackerApp(isLoggedIn: isLoggedIn));
}

class ExpenseTrackerApp extends StatelessWidget {
  final bool isLoggedIn;
  const ExpenseTrackerApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFB893FF),
          surface: Color(0xFF2D1B69),
        ),
        scaffoldBackgroundColor: const Color(0xFF1A0E3D),
        fontFamily: 'Roboto',
      ),
      home: isLoggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}
