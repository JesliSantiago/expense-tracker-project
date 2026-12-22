/// Helpers for reading values out of a Google Sheets row.
///
/// Rows are read with `UNFORMATTED_VALUE`, so numbers usually arrive as `num`,
/// but anything typed by hand in Sheets may arrive as a string, and trailing
/// empty cells are omitted entirely. These helpers tolerate all of that.
library;

Object? cellAt(List<Object?> row, int index) => index < row.length ? row[index] : null;

int? cellInt(List<Object?> row, int index) {
  final v = cellAt(row, index);
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v.trim()) ?? double.tryParse(v.trim())?.toInt();
  return null;
}

double cellDouble(List<Object?> row, int index) {
  final v = cellAt(row, index);
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v.replaceAll(',', '').trim()) ?? 0.0;
  return 0.0;
}

String cellString(List<Object?> row, int index) {
  final v = cellAt(row, index);
  return v == null ? '' : v.toString();
}
