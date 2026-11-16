import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/budget.dart';
import '../models/budget_summary.dart';
import '../models/income_entry.dart';
import '../models/saving_entry.dart';
import '../models/expense_category.dart';
import 'auth_service.dart';

class BudgetService {
  static Future<List<Budget>> fetchBudgets() async {
    final headers = await AuthService.authHeaders();
    final res = await http.get(Uri.parse('${ApiConfig.baseUrl}/budgets'), headers: headers);
    _checkStatus(res);
    return (jsonDecode(res.body) as List).map((j) => Budget.fromJson(j)).toList();
  }

  static Future<Budget> createBudget(int month, int year) async {
    final headers = await AuthService.authHeaders();
    final monthNames = ['', 'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'];
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/budgets'),
      headers: headers,
      body: jsonEncode({'month': month, 'year': year, 'label': '${monthNames[month]} $year'}),
    );
    _checkStatus(res, expected: 201);
    return Budget.fromJson(jsonDecode(res.body));
  }

  static Future<List<IncomeEntry>> fetchIncome(int budgetId) async {
    final headers = await AuthService.authHeaders();
    final res = await http.get(Uri.parse('${ApiConfig.baseUrl}/budgets/$budgetId/income'), headers: headers);
    _checkStatus(res);
    return (jsonDecode(res.body) as List).map((j) => IncomeEntry.fromJson(j)).toList();
  }

  static Future<List<SavingEntry>> fetchSavings(int budgetId) async {
    final headers = await AuthService.authHeaders();
    final res = await http.get(Uri.parse('${ApiConfig.baseUrl}/budgets/$budgetId/savings'), headers: headers);
    _checkStatus(res);
    return (jsonDecode(res.body) as List).map((j) => SavingEntry.fromJson(j)).toList();
  }

  static Future<List<ExpenseCategory>> fetchExpenses(int budgetId) async {
    final headers = await AuthService.authHeaders();
    final res = await http.get(Uri.parse('${ApiConfig.baseUrl}/budgets/$budgetId/expenses/categories'), headers: headers);
    _checkStatus(res);
    return (jsonDecode(res.body) as List).map((j) => ExpenseCategory.fromJson(j)).toList();
  }

  static Future<List<ExpenseCategory>> fetchOrCreateExpenseCategories(int budgetId) async {
    var cats = await fetchExpenses(budgetId);
    final hasFixed = cats.any((c) => c.name.toLowerCase().contains('fixed'));
    final hasVariable = cats.any((c) => c.name.toLowerCase().contains('variable'));
    if (!hasFixed) await addExpenseCategory(budgetId, 'Fixed Expenses');
    if (!hasVariable) await addExpenseCategory(budgetId, 'Variable Expenses');
    if (!hasFixed || !hasVariable) cats = await fetchExpenses(budgetId);
    return cats;
  }

  static Future<BudgetSummary> fetchSummary(int budgetId) async {
    final headers = await AuthService.authHeaders();
    final res = await http.get(Uri.parse('${ApiConfig.baseUrl}/budgets/$budgetId/summary'), headers: headers);
    _checkStatus(res);
    return BudgetSummary.fromJson(jsonDecode(res.body));
  }

  static Future<void> addIncomeEntry(int budgetId, String name, double projected, double actual) async {
    final headers = await AuthService.authHeaders();
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/budgets/$budgetId/income'),
      headers: headers,
      body: jsonEncode({'name': name, 'projected': projected, 'actual': actual, 'order': 0}),
    );
    _checkStatus(res, expected: 201);
  }

  static Future<void> addSavingEntry(int budgetId, String name, double projected, double actual) async {
    final headers = await AuthService.authHeaders();
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/budgets/$budgetId/savings'),
      headers: headers,
      body: jsonEncode({'name': name, 'projected': projected, 'actual': actual, 'order': 0}),
    );
    _checkStatus(res, expected: 201);
  }

  static Future<ExpenseCategory> addExpenseCategory(int budgetId, String name) async {
    final headers = await AuthService.authHeaders();
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/budgets/$budgetId/expenses/categories'),
      headers: headers,
      body: jsonEncode({'name': name, 'order': 0}),
    );
    _checkStatus(res, expected: 201);
    return ExpenseCategory.fromJson(jsonDecode(res.body));
  }

  static Future<void> addExpenseItem(int budgetId, int categoryId, String name, double projected, double actual) async {
    final headers = await AuthService.authHeaders();
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/budgets/$budgetId/expenses/categories/$categoryId/items'),
      headers: headers,
      body: jsonEncode({'name': name, 'projected': projected, 'actual': actual, 'order': 0}),
    );
    _checkStatus(res, expected: 201);
  }

  static Future<Budget> getOrCreateCurrentBudget() async {
    final now = DateTime.now();
    final budgets = await fetchBudgets();
    final existing = budgets.where((b) => b.month == now.month && b.year == now.year).toList();
    if (existing.isNotEmpty) return existing.first;
    return createBudget(now.month, now.year);
  }

  static void _checkStatus(http.Response res, {int expected = 200}) {
    if (res.statusCode != expected) {
      final detail = jsonDecode(res.body)['detail'] ?? 'Request failed (${res.statusCode})';
      throw Exception(detail);
    }
  }
}
