class BudgetSummary {
  final double totalIncomeProjected;
  final double totalIncomeActual;
  final double totalSavingsProjected;
  final double totalSavingsActual;
  final double totalExpensesProjected;
  final double totalExpensesActual;
  final double netProjected;
  final double netActual;
  final double pctIncomeSavedProjected;
  final double pctIncomeSavedActual;
  final double disposableProjected;
  final double disposableActual;

  BudgetSummary({
    required this.totalIncomeProjected,
    required this.totalIncomeActual,
    required this.totalSavingsProjected,
    required this.totalSavingsActual,
    required this.totalExpensesProjected,
    required this.totalExpensesActual,
    required this.netProjected,
    required this.netActual,
    required this.pctIncomeSavedProjected,
    required this.pctIncomeSavedActual,
    required this.disposableProjected,
    required this.disposableActual,
  });

  factory BudgetSummary.fromJson(Map<String, dynamic> j) => BudgetSummary(
        totalIncomeProjected: (j['total_income_projected'] as num).toDouble(),
        totalIncomeActual: (j['total_income_actual'] as num).toDouble(),
        totalSavingsProjected: (j['total_savings_projected'] as num).toDouble(),
        totalSavingsActual: (j['total_savings_actual'] as num).toDouble(),
        totalExpensesProjected: (j['total_expenses_projected'] as num).toDouble(),
        totalExpensesActual: (j['total_expenses_actual'] as num).toDouble(),
        netProjected: (j['net_projected'] as num).toDouble(),
        netActual: (j['net_actual'] as num).toDouble(),
        pctIncomeSavedProjected: (j['pct_income_saved_projected'] as num).toDouble(),
        pctIncomeSavedActual: (j['pct_income_saved_actual'] as num).toDouble(),
        disposableProjected: (j['disposable_projected'] as num).toDouble(),
        disposableActual: (j['disposable_actual'] as num).toDouble(),
      );
}
