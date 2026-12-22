import 'cells.dart';

class Budget {
  final int id;
  final int month;
  final int year;
  final String? label;

  Budget({required this.id, required this.month, required this.year, this.label});

  /// Columns: id | month | year | label | created_at
  static Budget? fromRow(List<Object?> row) {
    final id = cellInt(row, 0);
    final month = cellInt(row, 1);
    final year = cellInt(row, 2);
    if (id == null || month == null || year == null) return null;
    final label = cellString(row, 3);
    return Budget(id: id, month: month, year: year, label: label.isEmpty ? null : label);
  }

  String get displayLabel => label ?? '$year-${month.toString().padLeft(2, '0')}';
}
