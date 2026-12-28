import 'dart:convert';
import 'dart:io';

/// A very small server that answers like Supabase for activities, water_logs
/// and goals, so the real Notifiers can be tested without the internet.
class FakeActivityServer {
  final Map<String, List<Map<String, dynamic>>> tables = {
    'activities': [],
    'water_logs': [],
    'goals': [],
  };

  /// Requests to fail once, such as 'POST goals'.
  final List<String> failures = [];

  /// Every request received, such as 'GET goals'.
  final List<String> requests = [];

  /// The signed-in user. Real Supabase reads this from the login session.
  String currentUser = 'u1';

  late HttpServer _server;
  int _nextId = 1;

  String get url => 'http://localhost:${_server.port}';

  Future<void> start() async {
    _server = await HttpServer.bind('localhost', 0);
    _server.listen(_answer);
  }

  Future<void> stop() => _server.close(force: true);

  /// Puts a row in a table, as if it had been saved earlier.
  void seed(String table, Map<String, dynamic> row, {String user = 'u1'}) {
    final id = _nextId++;
    tables[table]!.add({
      ...row,
      'id': 'id$id',
      'user_id': user,
      'created_at': DateTime.utc(2026, 1, 1, 0, 0, id).toIso8601String(),
    });
  }

  Future<void> _answer(HttpRequest request) async {
    final table = request.uri.pathSegments.last;
    final filters = request.uri.queryParameters;
    final text = await utf8.decoder.bind(request).join();
    final rows = tables[table]!;
    requests.add('${request.method} $table');

    if (failures.remove('${request.method} $table')) {
      return _send(request, 400, {'message': 'fake failure', 'code': '400'});
    }

    if (request.method == 'GET') {
      final result = rows
          .where((row) => 'eq.${row['user_id']}' == filters['user_id'])
          .toList();
      _sort(result, filters['order']);
      await _send(request, 200, result);
    } else if (request.method == 'POST') {
      seed(table, jsonDecode(text), user: currentUser);
      await _send(request, 201, null);
    } else if (request.method == 'PATCH') {
      final row = rows.firstWhere((row) => 'eq.${row['id']}' == filters['id']);
      row.addAll(jsonDecode(text));
      await _send(request, 200, row);
    } else {
      rows.removeWhere((row) => 'eq.${row['id']}' == filters['id']);
      await _send(request, 204, null);
    }
  }

  /// Sorts by [order], which looks like log_date.desc.nullslast,id.asc
  void _sort(List<Map<String, dynamic>> rows, String? order) {
    if (order == null) return;
    rows.sort((a, b) {
      for (final part in order.split(',')) {
        final column = part.split('.').first;
        final result = '${a[column]}'.compareTo('${b[column]}');
        if (result != 0) return part.contains('.desc') ? -result : result;
      }
      return 0;
    });
  }

  Future<void> _send(HttpRequest request, int status, Object? body) async {
    request.response.statusCode = status;
    request.response.headers.contentType = ContentType.json;
    if (body != null) request.response.write(jsonEncode(body));
    await request.response.close();
  }
}
