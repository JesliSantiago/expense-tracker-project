class ExpenseItem {
  final int id;
  final int categoryId;
  final String name;
  final double projected;
  final double actual;
  final double difference;
  final int order;

  ExpenseItem({required this.id, required this.categoryId, required this.name, required this.projected, required this.actual, required this.difference, required this.order});

  factory ExpenseItem.fromJson(Map<String, dynamic> j) => ExpenseItem(
        id: j['id'],
        categoryId: j['category_id'],
        name: j['name'],
        projected: (j['projected'] as num).toDouble(),
        actual: (j['actual'] as num).toDouble(),
        difference: (j['difference'] as num).toDouble(),
        order: j['order'],
      );
}

class ExpenseCategory {
  final int id;
  final int budgetId;
  final String name;
  final int order;
  final List<ExpenseItem> items;

  ExpenseCategory({required this.id, required this.budgetId, required this.name, required this.order, required this.items});

  factory ExpenseCategory.fromJson(Map<String, dynamic> j) => ExpenseCategory(
        id: j['id'],
        budgetId: j['budget_id'],
        name: j['name'],
        order: j['order'],
        items: (j['items'] as List).map((i) => ExpenseItem.fromJson(i)).toList(),
      );
}
