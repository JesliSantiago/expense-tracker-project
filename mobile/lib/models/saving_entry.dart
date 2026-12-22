import 'cells.dart';

class SavingEntry {
  final int id;
  final int budgetId;
  final String name;
  final double projected;
  final double actual;
  final int order;

  SavingEntry({required this.id, required this.budgetId, required this.name, required this.projected, required this.actual, required this.order});

  double get difference => actual - projected;

  /// Columns: id | budget_id | name | projected | actual | order
  static SavingEntry? fromRow(List<Object?> row) {
    final id = cellInt(row, 0);
    final budgetId = cellInt(row, 1);
    if (id == null || budgetId == null) return null;
    return SavingEntry(
      id: id,
      budgetId: budgetId,
      name: cellString(row, 2),
      projected: cellDouble(row, 3),
      actual: cellDouble(row, 4),
      order: cellInt(row, 5) ?? 0,
    );
  }
}
