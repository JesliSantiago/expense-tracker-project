import 'package:flutter/material.dart';
import '../models/budget.dart';
import '../services/auth_service.dart';
import '../services/budget_service.dart';
import '../services/suggestion_service.dart';
import '../theme/app_colors.dart';
import 'budget_detail_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Budget? _currentBudget;
  List<Budget> _allBudgets = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final (current, all) = await BudgetService.loadBudgetsEnsuringCurrent();

      final now = DateTime.now();
      final prevMonth = now.month == 1 ? 12 : now.month - 1;
      final prevYear  = now.month == 1 ? now.year - 1 : now.year;
      final prevBudget = all.where((b) => b.month == prevMonth && b.year == prevYear).firstOrNull;
      if (prevBudget != null) await _seedFromBudget(prevBudget.id);

      setState(() {
        _currentBudget = current;
        _allBudgets = all;
      });
    } on NotSignedInException {
      // Google access expired or was revoked → back to login.
      await AuthService.signOut();
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _seedFromBudget(int budgetId) async {
    if (await SuggestionService.isSeededFromBudget(budgetId)) return;
    try {
      final data = await BudgetService.loadBudget(budgetId);

      await SuggestionService.seedNames('income',  data.income.map((e) => e.name).toList());
      await SuggestionService.seedNames('savings', data.savings.map((e) => e.name).toList());
      for (final cat in data.categories) {
        await SuggestionService.seedNames(cat.name.toLowerCase(), cat.items.map((i) => i.name).toList());
      }
      await SuggestionService.markBudgetSeeded(budgetId);
    } catch (_) {
      // Seeding is non-critical; ignore failures
    }
  }

  void _switchBudget(Budget budget) {
    setState(() => _currentBudget = budget);
    Navigator.pop(context); // close drawer
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF1A0E3D),
        body: Center(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('🐼', style: TextStyle(fontSize: 64)),
            SizedBox(height: 20),
            CircularProgressIndicator(color: Color(0xFFB893FF)),
          ],
        )),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🐼', style: TextStyle(fontSize: 64)),
                const SizedBox(height: 20),
                Text(_error!, textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.accentPink, fontSize: 14)),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: () async {
                    final nav = Navigator.of(context);
                    await AuthService.signOut();
                    if (mounted) {
                      nav.pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text('Sign In Again', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return BudgetDetailScreen(
      budget: _currentBudget!,
      allBudgets: _allBudgets,
      onBudgetSwitch: _switchBudget,
      onBudgetListChanged: _init,
    );
  }
}
