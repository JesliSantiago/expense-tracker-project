import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _loading = false;
  String? _error;

  Future<void> _signIn() async {
    setState(() { _loading = true; _error = null; });
    try {
      await AuthService.signIn();
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) {
        setState(() => _error = 'Google sign-in failed: ${e.description ?? e.code.name}');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(children: [
        // Background stars
        const Positioned(top: 60, left: 40,  child: Text('✦', style: TextStyle(color: Colors.white12, fontSize: 10))),
        const Positioned(top: 120, right: 60, child: Text('✦', style: TextStyle(color: Colors.white12, fontSize: 7))),
        const Positioned(top: 200, left: 80,  child: Text('·', style: TextStyle(color: Colors.white24, fontSize: 14))),
        const Positioned(top: 90, right: 120,  child: Text('✦', style: TextStyle(color: Colors.white12, fontSize: 6))),
        const Positioned(top: 300, right: 40,  child: Text('✦', style: TextStyle(color: Colors.white12, fontSize: 9))),

        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                // Character + title
                const Text('🐼', textAlign: TextAlign.center, style: TextStyle(fontSize: 72)),
                const SizedBox(height: 12),
                const Text('Expense Tracker',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                const Text('Track your money, reach your goals ✨',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSub, fontSize: 13)),
                const SizedBox(height: 36),

                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _signIn,
                    icon: _loading
                        ? const SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('G', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    label: const Text('Sign in with Google', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),

                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(_error!, textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.accentPink, fontSize: 13)),
                  ),

                const SizedBox(height: 20),
                const Text(
                  'Your budget is saved to a Google Sheet in your own Drive. '
                  'The app can only see files it creates.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.4),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
