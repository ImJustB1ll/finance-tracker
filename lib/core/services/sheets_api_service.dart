import 'package:dio/dio.dart';

import '../constants/sheet_constants.dart';
import 'auth_service.dart';

/// Typed Sheets API error. [code] is machine-readable so callers can
/// branch without string matching on [message].
class SheetsApiException implements Exception {
  const SheetsApiException(
    this.message, {
    this.code,
    this.statusCode,
    this.rawBody,
  });

  final String message;
  final String? code;
  final int? statusCode;
  final String? rawBody;

  @override
  String toString() =>
      'SheetsApiException(${code ?? statusCode ?? 'unknown'}): $message';
}

/// Raw rows per tab, headers excluded (row 2 onward). Each inner list is
/// a row — order matches `*Fields.headerOrder` for that tab. Use
/// [rowToMap] + `Model.fromJson` to convert to typed records.
class SheetsSnapshot {
  const SheetsSnapshot({
    required this.transaksi,
    required this.akun,
    required this.kategori,
    required this.hutang,
    required this.anggaran,
    required this.tabunganMeta,
  });

  final List<List<dynamic>> transaksi;
  final List<List<dynamic>> akun;
  final List<List<dynamic>> kategori;
  final List<List<dynamic>> hutang;
  final List<List<dynamic>> anggaran;
  final List<List<dynamic>> tabunganMeta;

  bool get isEmpty =>
      transaksi.isEmpty &&
      akun.isEmpty &&
      kategori.isEmpty &&
      hutang.isEmpty &&
      anggaran.isEmpty &&
      tabunganMeta.isEmpty;
}

/// Direct Google Sheets API v4 client.
///
/// Uses [AuthService] for bearer tokens. On 401 (expired token) it forces
/// a refresh via [AuthService.forceRefreshToken] and retries once.
///
/// ### Setup flow (Phase 2)
/// ```dart
/// final id = await SheetsApiService.instance.createAndInitializeSpreadsheet();
/// await SecureConfigService().setSpreadsheetId(id);
/// ```
///
/// ### Sync flow (Step 7 repository)
/// ```dart
/// final snap = await SheetsApiService.instance.fetchAll(spreadsheetId);
/// // → map rows to models via rowToMap(row, TxFields.headerOrder)
/// ```
class SheetsApiService {
  SheetsApiService({this._dio});

  static final SheetsApiService instance = SheetsApiService();

  static const String _baseUrl = 'https://sheets.googleapis.com/v4';
  static const Duration _timeout = Duration(seconds: 20);

  Dio? _dio;

  /// Cache: `spreadsheetId → { tabName → numeric sheetId }`.
  /// Numeric IDs are needed for `deleteDimension` batchUpdate requests.
  /// `spreadsheetId` itself is a string — a tab's numeric ID is separate
  /// and must be fetched once per spreadsheet.
  final Map<String, Map<String, int>> _sheetIdCache = {};

  Dio get _client {
    _dio ??= Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: _timeout,
        receiveTimeout: _timeout,
        sendTimeout: _timeout,
        headers: {'Accept': 'application/json'},
        contentType: Headers.jsonContentType,
      ),
    );
    return _dio!;
  }

  /// Clears the per-spreadsheet sheetId cache. Call this on Disconnect.
  void clearCache() => _sheetIdCache.clear();

  // ── Public API ─────────────────────────────────────────────────

  /// Creates a new spreadsheet in the user's Drive under `drive.file`
  /// with all six tabs pre-created (empty — headers not written yet).
  /// Returns the new spreadsheet ID.
  Future<String> createSpreadsheet({String title = 'Finance Tracker'}) async {
    final body = {
      'properties': {'title': title},
      'sheets': [
        for (final tab in SheetTabs.all)
          {
            'properties': {'title': tab},
          },
      ],
    };

    final res = await _request('POST', '/spreadsheets', data: body);
    final data = res.data as Map<String, dynamic>;
    final id = data['spreadsheetId'] as String?;
    if (id == null || id.isEmpty) {
      throw const SheetsApiException(
        'Create response missing spreadsheetId.',
        code: 'no_id',
      );
    }
    return id;
  }

  /// Writes the header row on every tab. Idempotent — safe to re-run.
  Future<void> initializeHeaders(String spreadsheetId) async {
    final data = {
      'valueInputOption': 'RAW',
      'data': [
        _headerRange(SheetTabs.transaksi, TxFields.headerOrder),
        _headerRange(SheetTabs.masterAkun, AccountFields.headerOrder),
        _headerRange(SheetTabs.masterKategori, CategoryFields.headerOrder),
        _headerRange(SheetTabs.hutangPiutang, DebtFields.headerOrder),
        _headerRange(SheetTabs.anggaran, BudgetFields.headerOrder),
        _headerRange(SheetTabs.rekeningTabungan, SavingsMetaFields.headerOrder),
      ],
    };

    await _request(
      'POST',
      '/spreadsheets/$spreadsheetId/values:batchUpdate',
      data: data,
    );
  }

  /// Convenience: create a fresh spreadsheet and immediately write all
  /// header rows. Used by SetupScreen in Phase 2.
  Future<String> createAndInitializeSpreadsheet({
    String title = 'Finance Tracker',
  }) async {
    final id = await createSpreadsheet(title: title);
    await initializeHeaders(id);
    return id;
  }

  /// Reads every data tab in one request. Returns raw rows (row 2+) per
  /// tab — no header row included.
  ///
  /// Uses `valueRenderOption=UNFORMATTED_VALUE` so numbers come as num,
  /// booleans as bool, dates (if the user manually edited a cell to be
  /// a Date) as serial numbers — `parseDate` handles all three.
  Future<SheetsSnapshot> fetchAll(String spreadsheetId) async {
    final ranges = [
      '${SheetTabs.transaksi}!A2:J',
      '${SheetTabs.masterAkun}!A2:F',
      '${SheetTabs.masterKategori}!A2:F',
      '${SheetTabs.hutangPiutang}!A2:J',
      '${SheetTabs.anggaran}!A2:F',
      '${SheetTabs.rekeningTabungan}!A2:F',
    ];

    final res = await _request(
      'GET',
      '/spreadsheets/$spreadsheetId/values:batchGet',
      query: {'ranges': ranges, 'valueRenderOption': 'UNFORMATTED_VALUE'},
    );

    final data = res.data as Map<String, dynamic>;
    final valueRanges =
        (data['valueRanges'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    final rowsByTab = <String, List<List<dynamic>>>{};
    for (final vr in valueRanges) {
      final range = vr['range'] as String? ?? '';
      final tab = _extractTabName(range);
      final values =
          (vr['values'] as List?)
              ?.map((r) => (r as List).cast<dynamic>())
              .toList() ??
          <List<dynamic>>[];
      rowsByTab[tab] = values;
    }

    return SheetsSnapshot(
      transaksi: rowsByTab[SheetTabs.transaksi] ?? const [],
      akun: rowsByTab[SheetTabs.masterAkun] ?? const [],
      kategori: rowsByTab[SheetTabs.masterKategori] ?? const [],
      hutang: rowsByTab[SheetTabs.hutangPiutang] ?? const [],
      anggaran: rowsByTab[SheetTabs.anggaran] ?? const [],
      tabunganMeta: rowsByTab[SheetTabs.rekeningTabungan] ?? const [],
    );
  }

  /// Appends a row to the bottom of [tab]. [row] must be in the exact
  /// column order (`*Fields.headerOrder`).
  Future<void> appendRow({
    required String spreadsheetId,
    required String tab,
    required List<dynamic> row,
  }) async {
    final endCol = _columnLetter(row.length);
    final range = '$tab!A:$endCol';

    await _request(
      'POST',
      '/spreadsheets/$spreadsheetId/values/${Uri.encodeComponent(range)}:append',
      query: {'valueInputOption': 'RAW', 'insertDataOption': 'INSERT_ROWS'},
      data: {
        'values': [row],
      },
    );
  }

  /// Replaces one row. [rowIndex] is 1-based (matches the sheet's own
  /// row numbers — row 1 is the header). Use [findRowIndexById] to
  /// resolve an ID to its row index first.
  Future<void> updateRow({
    required String spreadsheetId,
    required String tab,
    required int rowIndex,
    required List<dynamic> row,
  }) async {
    final endCol = _columnLetter(row.length);
    final range = '$tab!A$rowIndex:$endCol$rowIndex';

    await _request(
      'PUT',
      '/spreadsheets/$spreadsheetId/values/${Uri.encodeComponent(range)}',
      query: {'valueInputOption': 'RAW'},
      data: {
        'values': [row],
      },
    );
  }

  /// Deletes one row. [rowIndex] is 1-based.
  ///
  /// Uses `spreadsheets.batchUpdate` with `deleteDimension`, which needs
  /// the tab's *numeric* sheetId (not the name) — fetched once via
  /// [_getSheetId] and cached for the instance lifetime.
  Future<void> deleteRow({
    required String spreadsheetId,
    required String tab,
    required int rowIndex,
  }) async {
    final sheetId = await _getSheetId(spreadsheetId, tab);

    await _request(
      'POST',
      '/spreadsheets/$spreadsheetId:batchUpdate',
      data: {
        'requests': [
          {
            'deleteDimension': {
              'range': {
                'sheetId': sheetId,
                'dimension': 'ROWS',
                'startIndex': rowIndex - 1, // 0-based
                'endIndex': rowIndex,
              },
            },
          },
        ],
      },
    );
  }

  /// Finds the 1-based row index of [id] by scanning column A of [tab].
  /// Returns `null` when the ID isn't found. Row 1 (header) is skipped.
  Future<int?> findRowIndexById({
    required String spreadsheetId,
    required String tab,
    required String id,
  }) async {
    final range = '$tab!A:A';

    final res = await _request(
      'GET',
      '/spreadsheets/$spreadsheetId/values/${Uri.encodeComponent(range)}',
    );

    final data = res.data as Map<String, dynamic>;
    final values = (data['values'] as List?)?.cast<List>() ?? [];

    // values[0] = header row → sheet row 1. Skip it.
    for (var i = 1; i < values.length; i++) {
      final row = values[i];
      if (row.isNotEmpty && row[0].toString() == id) {
        return i + 1; // 1-based sheet row
      }
    }
    return null;
  }

  // ── Internals ──────────────────────────────────────────────────

  /// Performs an authenticated request. On 401, force-refreshes the
  /// token via [AuthService.forceRefreshToken] and retries once. Maps
  /// [DioException] → [SheetsApiException].
  Future<Response<dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? query,
    dynamic data,
  }) async {
    final token = await _getAccessTokenOrThrow();
    try {
      return await _client.request(
        path,
        data: data,
        queryParameters: query,
        options: Options(method: method, headers: _authHeaders(token)),
      );
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) {
        throw _toApiException(e);
      }
      // Token expired — refresh and retry once.
      final fresh = await _forceRefreshOrThrow();
      try {
        return await _client.request(
          path,
          data: data,
          queryParameters: query,
          options: Options(method: method, headers: _authHeaders(fresh)),
        );
      } on DioException catch (e2) {
        throw _toApiException(e2);
      }
    }
  }

  Future<String> _getAccessTokenOrThrow() async {
    try {
      return await AuthService.instance.getAccessToken();
    } on AuthException catch (e) {
      throw SheetsApiException(
        'Not signed in to Google. ${e.message}',
        code: 'not_authenticated',
      );
    }
  }

  Future<String> _forceRefreshOrThrow() async {
    try {
      return await AuthService.instance.forceRefreshToken();
    } on AuthException catch (e) {
      throw SheetsApiException(
        'Session expired — please sign in again. ${e.message}',
        code: 'session_expired',
      );
    }
  }

  Map<String, String> _authHeaders(String token) => {
    'Authorization': 'Bearer $token',
  };

  SheetsApiException _toApiException(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;

    String? serverMessage;
    if (data is Map) {
      final err = data['error'];
      if (err is Map) {
        serverMessage = err['message']?.toString();
      }
    }

    if (status == 401) {
      return SheetsApiException(
        serverMessage ?? 'Unauthorized — token may be expired.',
        code: 'auth_expired',
        statusCode: status,
      );
    }
    if (status == 403) {
      return SheetsApiException(
        serverMessage ??
            'Forbidden — check the drive.file scope and sheet ownership.',
        code: 'forbidden',
        statusCode: status,
      );
    }
    if (status == 404) {
      return SheetsApiException(
        serverMessage ?? 'Spreadsheet or range not found.',
        code: 'not_found',
        statusCode: status,
      );
    }
    if (status == 429) {
      return SheetsApiException(
        serverMessage ?? 'Rate limit exceeded. Try again shortly.',
        code: 'rate_limited',
        statusCode: status,
      );
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const SheetsApiException(
        'Request timed out. Check your connection.',
        code: 'timeout',
      );
    }
    if (e.type == DioExceptionType.connectionError) {
      return const SheetsApiException(
        'Cannot reach Google Sheets. Check your connection.',
        code: 'network',
      );
    }

    return SheetsApiException(
      serverMessage ?? e.message ?? 'Unknown Sheets API error.',
      code: 'unknown',
      statusCode: status,
    );
  }

  Map<String, dynamic> _headerRange(String tab, List<String> headers) {
    final endCol = _columnLetter(headers.length);
    return {
      'range':
          '$tab!A1:$endCol'
          '1',
      'values': [headers],
    };
  }

  String _extractTabName(String range) {
    final bang = range.indexOf('!');
    if (bang == -1) return range;
    var tab = range.substring(0, bang);
    if (tab.startsWith("'") && tab.endsWith("'") && tab.length >= 2) {
      tab = tab.substring(1, tab.length - 1);
    }
    return tab;
  }

  /// `1 → A`, `26 → Z`, `27 → AA`, etc.
  String _columnLetter(int count) {
    if (count <= 0) return 'A';
    var n = count;
    final chars = <int>[];
    while (n > 0) {
      n--;
      chars.insert(0, 65 + (n % 26)); // 'A' = 65
      n = n ~/ 26;
    }
    return String.fromCharCodes(chars);
  }

  Future<int> _getSheetId(String spreadsheetId, String tab) async {
    final cached = _sheetIdCache[spreadsheetId];
    if (cached != null && cached.containsKey(tab)) {
      return cached[tab]!;
    }

    final res = await _request(
      'GET',
      '/spreadsheets/$spreadsheetId',
      query: {'fields': 'sheets.properties'},
    );

    final data = res.data as Map<String, dynamic>;
    final sheets =
        (data['sheets'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    final map = <String, int>{};
    for (final s in sheets) {
      final props = s['properties'] as Map<String, dynamic>?;
      if (props == null) continue;
      final title = props['title'] as String?;
      final id = props['sheetId'] as int?;
      if (title != null && id != null) {
        map[title] = id;
      }
    }
    _sheetIdCache[spreadsheetId] = map;

    final found = map[tab];
    if (found == null) {
      throw SheetsApiException(
        'Tab "$tab" not found in spreadsheet.',
        code: 'sheet_not_found',
      );
    }
    return found;
  }
}
