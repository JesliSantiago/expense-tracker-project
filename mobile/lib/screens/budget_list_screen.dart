import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/budget.dart';
import '../services/auth_service.dart';
import '../services/budget_service.dart';
import 'budget_detail_screen.dart';
import 'login_screen.dart';

class BudgetListScreen extends StatefulWidget {
  const BudgetListScreen({super.key});

  @override
  State<BudgetListScreen> createState() => _BudgetListScreenState();
}

class _BudgetListScreenState extends State<BudgetListScreen> {
  List<Budget> _budgets = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final budgets = await BudgetService.fetchBudgets();
      setState(() => _budgets = budgets);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showCreateDialog() async {
    final now = DateTime.now();
    int selectedMonth = now.month;
    int selectedYear = now.year;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final months = ['January','February','March','April','May','June',
              'July','August','September','October','November','December'];
          return AlertDialog(
            backgroundColor: const Color(0xFF1A2740),
            title: const Text('New Budget', style: TextStyle(color: Colors.white)),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<int>(
                value: selectedMonth,
                dropdownColor: const Color(0xFF1A2740),
                style: const TextStyle(color: Colors.white),
                decoration: _dropdownDecoration('Month'),
                items: List.generate(12, (i) => DropdownMenuItem(value: i + 1, child: Text(months[i]))),
                onChanged: (v) => setDialogState(() => selectedMonth = v!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: selectedYear,
                dropdownColor: const Color(0xFF1A2740),
                style: const TextStyle(color: Colors.white),
                decoration: _dropdownDecoration('Year'),
                items: List.generate(5, (i) => now.year + i - 1)
                    .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                    .toList(),
                onChanged: (v) => setDialogState(() => selectedYear = v!),
              ),
            ]),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Color(0xFF8899AA)))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4ECDC4)),
                onPressed: () async {
                  Navigator.pop(ctx);
                  try {
                    await BudgetService.createBudget(selectedMonth, selectedYear);
                    _load();
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                    }
                  }
                },
                child: const Text('Create', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  InputDecoration _dropdownDecoration(String label) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF8899AA)),
        filled: true,
        fillColor: const Color(0xFF0F1B2D),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1B2D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1B2D),
        elevation: 0,
        title: const Text('My Budgets', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF8899AA)),
            onPressed: () async {
              await AuthService.logout();
              if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF4ECDC4),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Budget', style: TextStyle(color: Colors.white)),
        onPressed: _showCreateDialog,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF4ECDC4)))
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: Color(0xFFFF6B6B))))
              : _budgets.isEmpty
                  ? _emptyState()
                  : RefreshIndicator(
                      color: const Color(0xFF4ECDC4),
                      onRefresh: _load,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _budgets.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _BudgetCard(budget: _budgets[i], onTap: () async {
                          await Navigator.push(context, MaterialPageRoute(
                            builder: (_) => BudgetDetailScreen(budget: _budgets[i]),
                          ));
                          _load();
                        }),
                      ),
                    ),
    );
  }

  Widget _emptyState() => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.account_balance_wallet_outlined, size: 72, color: Color(0xFF2A3D5A)),
          const SizedBox(height: 16),
          const Text('No budgets yet', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Tap "New Budget" to get started', style: TextStyle(color: Color(0xFF8899AA))),
        ]),
      );
}

class _BudgetCard extends StatelessWidget {
  final Budget budget;
  final VoidCallback onTap;

  const _BudgetCard({required this.budget, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final monthNames = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2740),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: const Color(0xFF4ECDC4).withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(monthNames[budget.month], style: const TextStyle(color: Color(0xFF4ECDC4), fontSize: 12, fontWeight: FontWeight.bold)),
              Text('${budget.year}', style: const TextStyle(color: Color(0xFF4ECDC4), fontSize: 11)),
            ]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(budget.displayLabel,
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF8899AA)),
        ]),
      ),
    );
  }
}
