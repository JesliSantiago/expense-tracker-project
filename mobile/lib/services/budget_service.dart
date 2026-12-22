import '../models/budget.dart';
import '../models/budget_summary.dart';
import '../models/expense_category.dart';
import '../models/income_entry.dart';
import '../models/saving_entry.dart';
import 'auth_service.dart';
import 'sheets_store.dart';

/// Everything shown on one month's budget screen, loaded in a single read.
class BudgetData {
  final List<IncomeEntry> income;
  final List<SavingEntry> savings;
  final List<ExpenseCategory> categories;
  final BudgetSummary summary;

  BudgetData({required this.income, required this.savings, required this.categories})
      : summary = BudgetSummary.compute(income: income, savings: savings, categories: categories);
}

/// Budget data access, backed by the user's Google Sheet (see [SheetsStore]).
class BudgetService {
  static const _monthNames = ['', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'];

  static Future<T> _withStore<T>(Future<T> Function(SheetsStore store) action) =>
      AuthService.withClient((client) async => action(await SheetsStore.open(client)));

  /// Sorts rows by their `order` column, then by id (i.e. insertion order).
  static List<T> _sorted<T>(Iterable<T> rows, int Function(T) order, int Function(T) id) =>
      rows.toList()..sort((a, b) => order(a) != order(b) ? order(a).compareTo(order(b)) : id(a).compareTo(id(b)));

  /// All budgets, newest month first.
  static Future<List<Budget>> fetchBudgets() => _withStore((store) async {
        final rows = (await store.read([SheetsStore.budgets]))[SheetsStore.budgets]!;
        return _parseBudgets(rows);
      });

  static List<Budget> _parseBudgets(List<List<Object?>> rows) =>
      _newestFirst(rows.map(Budget.fromRow).whereType<Budget>());

  static List<Budget> _newestFirst(Iterable<Budget> budgets) => budgets.toList()
    ..sort((a, b) => b.year != a.year ? b.year.compareTo(a.year) : b.month.compareTo(a.month));

  /// Returns all budgets, creating one for the current month if it is missing.
  static Future<(Budget current, List<Budget> all)> loadBudgetsEnsuringCurrent() =>
      _withStore((store) async {
        final now = DateTime.now();
        final all = _parseBudgets((await store.read([SheetsStore.budgets]))[SheetsStore.budgets]!);
        final existing = all.where((b) => b.month == now.month && b.year == now.year).firstOrNull;
        if (existing != null) return (existing, all);

        final created = await _insertBudget(store, now.month, now.year);
        return (created, _newestFirst([created, ...all]));
      });

  static Future<Budget> createBudget(int month, int year) => _withStore((store) async {
        final all = _parseBudgets((await store.read([SheetsStore.budgets]))[SheetsStore.budgets]!);
        if (all.any((b) => b.month == month && b.year == year)) {
          throw Exception('A budget for ${_monthNames[month]} $year already exists');
        }
        return _insertBudget(store, month, year);
      });

  static Future<Budget> _insertBudget(SheetsStore store, int month, int year) async {
    final label = '${_monthNames[month]} $year';
    final id = await store.insert(
        SheetsStore.budgets, [month, year, label, DateTime.now().toUtc().toIso8601String()]);
    return Budget(id: id, month: month, year: year, label: label);
  }

  /// Loads income, savings and expenses for a budget in one request. Makes
  /// sure the default "Fixed Expenses" / "Variable Expenses" categories exist.
  static Future<BudgetData> loadBudget(int budgetId) => _withStore((store) async {
        var data = await _readBudget(store, budgetId);
        final hasFixed = data.categories.any((c) => c.name.toLowerCase().contains('fixed'));
        final hasVariable = data.categories.any((c) => c.name.toLowerCase().contains('variable'));
        if (!hasFixed) await store.insert(SheetsStore.expenseCategories, [budgetId, 'Fixed Expenses', 0]);
        if (!hasVariable) await store.insert(SheetsStore.expenseCategories, [budgetId, 'Variable Expenses', 1]);
        if (!hasFixed || !hasVariable) data = await _readBudget(store, budgetId);
        return data;
      });

  static Future<BudgetData> _readBudget(SheetsStore store, int budgetId) async {
    final t = await store.read([
      SheetsStore.income,
      SheetsStore.savings,
      SheetsStore.expenseCategories,
      SheetsStore.expenseItems,
    ]);
    final income = _sorted(
      t[SheetsStore.income]!.map(IncomeEntry.fromRow).whereType<IncomeEntry>().where((e) => e.budgetId == budgetId),
      (e) => e.order, (e) => e.id,
    );
    final savings = _sorted(
      t[SheetsStore.savings]!.map(SavingEntry.fromRow).whereType<SavingEntry>().where((e) => e.budgetId == budgetId),
      (e) => e.order, (e) => e.id,
    );
    final items = _sorted(
      t[SheetsStore.expenseItems]!.map(ExpenseItem.fromRow).whereType<ExpenseItem>(),
      (e) => e.order, (e) => e.id,
    );
    final categories = _sorted(
      t[SheetsStore.expenseCategories]!
          .map((row) => ExpenseCategory.fromRow(row, items))
          .whereType<ExpenseCategory>()
          .where((c) => c.budgetId == budgetId),
      (c) => c.order, (c) => c.id,
    );
    return BudgetData(income: income, savings: savings, categories: categories);
  }

  static Future<void> addIncomeEntry(int budgetId, String name, double projected, double actual) =>
      _withStore((store) => store.insert(SheetsStore.income, [budgetId, name, projected, actual, 0]));

  static Future<void> addSavingEntry(int budgetId, String name, double projected, double actual) =>
      _withStore((store) => store.insert(SheetsStore.savings, [budgetId, name, projected, actual, 0]));

  static Future<void> addExpenseItem(int categoryId, String name, double projected, double actual) =>
      _withStore((store) => store.insert(SheetsStore.expenseItems, [categoryId, name, projected, actual, 0]));
}
