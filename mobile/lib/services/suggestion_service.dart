import 'package:shared_preferences/shared_preferences.dart';

class SuggestionService {
  static Future<List<String>> getHistory(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('suggestions_$key') ?? [];
  }

  static Future<void> addEntry(String key, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('suggestions_$key') ?? [];
    list.remove(trimmed);
    list.insert(0, trimmed);
    if (list.length > 50) list.removeLast();
    await prefs.setStringList('suggestions_$key', list);
  }

  static Future<void> seedNames(String key, List<String> names) async {
    for (final name in names) {
      await addEntry(key, name);
    }
  }

  static Future<bool> isSeededFromBudget(int budgetId) async {
    final prefs = await SharedPreferences.getInstance();
    final seeded = prefs.getStringList('suggestions_seeded_budgets') ?? [];
    return seeded.contains(budgetId.toString());
  }

  static Future<void> markBudgetSeeded(int budgetId) async {
    final prefs = await SharedPreferences.getInstance();
    final seeded = prefs.getStringList('suggestions_seeded_budgets') ?? [];
    if (!seeded.contains(budgetId.toString())) {
      seeded.add(budgetId.toString());
      await prefs.setStringList('suggestions_seeded_budgets', seeded);
    }
  }
}
