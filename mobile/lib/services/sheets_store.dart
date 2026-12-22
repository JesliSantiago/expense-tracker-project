import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:googleapis_auth/googleapis_auth.dart' show AuthClient;
import '../config/google_config.dart';
import '../models/cells.dart';

/// A tiny "database" on top of one Google Spreadsheet in the user's Drive.
///
/// Each table is a tab whose first row is a header and whose column A is a
/// numeric `id`. Columns must stay in the order listed in [tables].
class SheetsStore {
  static const budgets = 'Budgets';
  static const income = 'Income';
  static const savings = 'Savings';
  static const expenseCategories = 'ExpenseCategories';
  static const expenseItems = 'ExpenseItems';

  static const tables = <String, List<String>>{
    budgets: ['id', 'month', 'year', 'label', 'created_at'],
    income: ['id', 'budget_id', 'name', 'projected', 'actual', 'order'],
    savings: ['id', 'budget_id', 'name', 'projected', 'actual', 'order'],
    expenseCategories: ['id', 'budget_id', 'name', 'order'],
    expenseItems: ['id', 'category_id', 'name', 'projected', 'actual', 'order'],
  };

  /// Hidden Drive property used to find the spreadsheet again, even if renamed.
  static const _tagKey = 'app';
  static const _tagValue = 'expense_tracker';

  /// Resolved once per signed-in session; cleared by [reset].
  static String? _spreadsheetId;

  static void reset() => _spreadsheetId = null;

  final sheets.SheetsApi _api;
  final String _id;
  SheetsStore._(this._api, this._id);

  /// Finds the user's spreadsheet (creating it on first use), makes sure every
  /// table tab exists, and returns a store bound to it.
  static Future<SheetsStore> open(AuthClient client) async {
    final api = sheets.SheetsApi(client);
    final id = _spreadsheetId ??= await _findOrCreate(client, api);
    return SheetsStore._(api, id);
  }

  static Future<String> _findOrCreate(AuthClient client, sheets.SheetsApi api) async {
    final driveApi = drive.DriveApi(client);
    final found = await driveApi.files.list(
      q: "appProperties has { key='$_tagKey' and value='$_tagValue' } "
          "and mimeType='application/vnd.google-apps.spreadsheet' and trashed=false",
      spaces: 'drive',
      orderBy: 'createdTime',
      $fields: 'files(id)',
    );
    final existingId = found.files?.firstOrNull?.id;
    if (existingId != null) {
      await _ensureTabs(api, existingId);
      return existingId;
    }

    final created = await api.spreadsheets.create(
      sheets.Spreadsheet(
        properties: sheets.SpreadsheetProperties(title: GoogleConfig.spreadsheetTitle),
        sheets: [for (final name in tables.keys) _newTab(name)],
      ),
      $fields: 'spreadsheetId',
    );
    final id = created.spreadsheetId!;
    await _writeHeaders(api, id, tables.keys);
    await driveApi.files.update(drive.File(appProperties: {_tagKey: _tagValue}), id);
    return id;
  }

  static sheets.Sheet _newTab(String name) => sheets.Sheet(
        properties: sheets.SheetProperties(
          title: name,
          gridProperties: sheets.GridProperties(frozenRowCount: 1),
        ),
      );

  /// Re-creates any table tab the user deleted by hand.
  static Future<void> _ensureTabs(sheets.SheetsApi api, String id) async {
    final meta = await api.spreadsheets.get(id, $fields: 'sheets.properties.title');
    final present = {for (final s in meta.sheets ?? <sheets.Sheet>[]) s.properties?.title};
    final missing = tables.keys.where((t) => !present.contains(t)).toList();
    if (missing.isEmpty) return;
    await api.spreadsheets.batchUpdate(
      sheets.BatchUpdateSpreadsheetRequest(requests: [
        for (final name in missing)
          sheets.Request(addSheet: sheets.AddSheetRequest(properties: _newTab(name).properties)),
      ]),
      id,
    );
    await _writeHeaders(api, id, missing);
  }

  static Future<void> _writeHeaders(sheets.SheetsApi api, String id, Iterable<String> names) =>
      api.spreadsheets.values.batchUpdate(
        sheets.BatchUpdateValuesRequest(
          valueInputOption: 'RAW',
          data: [
            for (final name in names)
              sheets.ValueRange(range: "'$name'!A1", values: [tables[name]!]),
          ],
        ),
        id,
      );

  /// Reads the data rows (header excluded) of several tables in one request.
  Future<Map<String, List<List<Object?>>>> read(List<String> names) async {
    final res = await _api.spreadsheets.values.batchGet(
      _id,
      ranges: [for (final n in names) "'$n'"],
      valueRenderOption: 'UNFORMATTED_VALUE',
    );
    final ranges = res.valueRanges ?? [];
    return {
      for (var i = 0; i < names.length; i++)
        names[i]: (i < ranges.length ? ranges[i].values ?? <List<Object?>>[] : <List<Object?>>[])
            .skip(1)
            .toList(),
    };
  }

  /// Appends a row to [table] and returns its new id. [values] are the
  /// columns after `id`, in the order given in [tables].
  Future<int> insert(String table, List<Object?> values) async {
    final ids = await _api.spreadsheets.values
        .get(_id, "'$table'!A2:A", valueRenderOption: 'UNFORMATTED_VALUE');
    var maxId = 0;
    for (final row in ids.values ?? <List<Object?>>[]) {
      final v = cellInt(row, 0);
      if (v != null && v > maxId) maxId = v;
    }
    final id = maxId + 1;
    await _api.spreadsheets.values.append(
      sheets.ValueRange(values: [
        [id, ...values],
      ]),
      _id,
      "'$table'!A1",
      valueInputOption: 'RAW',
      insertDataOption: 'INSERT_ROWS',
    );
    return id;
  }
}
