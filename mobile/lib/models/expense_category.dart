import 'cells.dart';

class ExpenseItem {
  final int id;
  final int categoryId;
  final String name;
  final double projected;
  final double actual;
  final int order;

  ExpenseItem({required this.id, required this.categoryId, required this.name, required this.projected, required this.actual, required this.order});

  double get difference => actual - projected;

  /// Columns: id | category_id | name | projected | actual | order
  static ExpenseItem? fromRow(List<Object?> row) {
    final id = cellInt(row, 0);
    final categoryId = cellInt(row, 1);
    if (id == null || categoryId == null) return null;
    return ExpenseItem(
      id: id,
      categoryId: categoryId,
      name: cellString(row, 2),
      projected: cellDouble(row, 3),
      actual: cellDouble(row, 4),
      order: cellInt(row, 5) ?? 0,
    );
  }
}

class ExpenseCategory {
  final int id;
  final int budgetId;
  final String name;
  final int order;
  final List<ExpenseItem> items;

  ExpenseCategory({required this.id, required this.budgetId, required this.name, required this.order, required this.items});

  /// Columns: id | budget_id | name | order. Items are attached separately.
  static ExpenseCategory? fromRow(List<Object?> row, List<ExpenseItem> allItems) {
    final id = cellInt(row, 0);
    final budgetId = cellInt(row, 1);
    if (id == null || budgetId == null) return null;
    return ExpenseCategory(
      id: id,
      budgetId: budgetId,
      name: cellString(row, 2),
      order: cellInt(row, 3) ?? 0,
      items: allItems.where((i) => i.categoryId == id).toList(),
    );
  }
}
