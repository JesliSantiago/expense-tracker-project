class Budget {
  final int id;
  final int userId;
  final int month;
  final int year;
  final String? label;

  Budget({required this.id, required this.userId, required this.month, required this.year, this.label});

  factory Budget.fromJson(Map<String, dynamic> j) => Budget(
        id: j['id'],
        userId: j['user_id'],
        month: j['month'],
        year: j['year'],
        label: j['label'],
      );

  String get displayLabel => label ?? '$year-${month.toString().padLeft(2, '0')}';
}
