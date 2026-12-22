import 'package:flutter_test/flutter_test.dart';

import 'package:expense_tracker/models/budget.dart';
import 'package:expense_tracker/models/budget_summary.dart';
import 'package:expense_tracker/models/expense_category.dart';
import 'package:expense_tracker/models/income_entry.dart';
import 'package:expense_tracker/models/saving_entry.dart';

void main() {
  group('parsing sheet rows', () {
    test('reads numbers that arrive as num or as hand-typed strings', () {
      final e = IncomeEntry.fromRow([1, 7, 'Salary', 50000, '1,250.50'])!;
      expect(e.id, 1);
      expect(e.budgetId, 7);
      expect(e.projected, 50000);
      expect(e.actual, 1250.5);
      expect(e.order, 0); // trailing empty cell omitted by the API
      expect(e.difference, 1250.5 - 50000);
    });

    test('skips rows without a valid id', () {
      expect(Budget.fromRow(['', 11, 2026]), isNull);
      expect(SavingEntry.fromRow([]), isNull);
    });

    test('budget label falls back to year-month', () {
      expect(Budget.fromRow([1, 3, 2026])!.displayLabel, '2026-03');
      expect(Budget.fromRow([1, 3, 2026, 'March 2026'])!.displayLabel, 'March 2026');
    });

    test('categories pick up only their own items', () {
      final items = [
        ExpenseItem.fromRow([1, 10, 'Rent', 15000, 15000])!,
        ExpenseItem.fromRow([2, 11, 'Food', 5000, 6000])!,
      ];
      final cat = ExpenseCategory.fromRow([10, 1, 'Fixed Expenses', 0], items)!;
      expect(cat.items.map((i) => i.name), ['Rent']);
    });
  });

  test('summary matches the old backend formulas', () {
    final s = BudgetSummary.compute(
      income: [IncomeEntry.fromRow([1, 1, 'Salary', 1000, 800])!],
      savings: [SavingEntry.fromRow([1, 1, 'Emergency', 100, 200])!],
      categories: [
        ExpenseCategory.fromRow([1, 1, 'Fixed', 0], [
          ExpenseItem.fromRow([1, 1, 'Rent', 500, 450])!,
        ])!,
      ],
    );
    expect(s.netProjected, 500);
    expect(s.netActual, 350);
    expect(s.pctIncomeSavedActual, 25);
    expect(s.disposableActual, 800 - 200 - 450);
    expect(BudgetSummary.compute(income: [], savings: [], categories: []).pctIncomeSavedActual, 0);
  });
}
