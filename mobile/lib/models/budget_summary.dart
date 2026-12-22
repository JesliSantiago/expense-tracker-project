import 'expense_category.dart';
import 'income_entry.dart';
import 'saving_entry.dart';

class BudgetSummary {
  final double totalIncomeProjected;
  final double totalIncomeActual;
  final double totalSavingsProjected;
  final double totalSavingsActual;
  final double totalExpensesProjected;
  final double totalExpensesActual;

  BudgetSummary({
    required this.totalIncomeProjected,
    required this.totalIncomeActual,
    required this.totalSavingsProjected,
    required this.totalSavingsActual,
    required this.totalExpensesProjected,
    required this.totalExpensesActual,
  });

  factory BudgetSummary.compute({
    required List<IncomeEntry> income,
    required List<SavingEntry> savings,
    required List<ExpenseCategory> categories,
  }) {
    final items = categories.expand((c) => c.items);
    return BudgetSummary(
      totalIncomeProjected: income.fold(0.0, (s, e) => s + e.projected),
      totalIncomeActual: income.fold(0.0, (s, e) => s + e.actual),
      totalSavingsProjected: savings.fold(0.0, (s, e) => s + e.projected),
      totalSavingsActual: savings.fold(0.0, (s, e) => s + e.actual),
      totalExpensesProjected: items.fold(0.0, (s, e) => s + e.projected),
      totalExpensesActual: items.fold(0.0, (s, e) => s + e.actual),
    );
  }

  /// Income − expenses.
  double get netProjected => totalIncomeProjected - totalExpensesProjected;
  double get netActual => totalIncomeActual - totalExpensesActual;

  /// Savings as a percentage of income (0 when there is no income).
  double get pctIncomeSavedProjected =>
      totalIncomeProjected == 0 ? 0.0 : totalSavingsProjected / totalIncomeProjected * 100;
  double get pctIncomeSavedActual =>
      totalIncomeActual == 0 ? 0.0 : totalSavingsActual / totalIncomeActual * 100;

  /// Income − savings − expenses.
  double get disposableProjected => totalIncomeProjected - totalSavingsProjected - totalExpensesProjected;
  double get disposableActual => totalIncomeActual - totalSavingsActual - totalExpensesActual;
}
