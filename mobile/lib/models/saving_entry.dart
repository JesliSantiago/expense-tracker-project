class SavingEntry {
  final int id;
  final int budgetId;
  final String name;
  final double projected;
  final double actual;
  final double difference;
  final int order;

  SavingEntry({required this.id, required this.budgetId, required this.name, required this.projected, required this.actual, required this.difference, required this.order});

  factory SavingEntry.fromJson(Map<String, dynamic> j) => SavingEntry(
        id: j['id'],
        budgetId: j['budget_id'],
        name: j['name'],
        projected: (j['projected'] as num).toDouble(),
        actual: (j['actual'] as num).toDouble(),
        difference: (j['difference'] as num).toDouble(),
        order: j['order'],
      );
}
