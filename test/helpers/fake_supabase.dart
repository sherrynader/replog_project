import 'dart:convert';
import 'dart:io';

/// A very small server that answers like Supabase. It keeps two tables in
/// memory so the real WorkoutsNotifier can be tested without the internet.
class FakeSupabase {
  final List<Map<String, dynamic>> workouts = [];
  final List<Map<String, dynamic>> exercises = [];

  /// Requests to fail, such as 'POST workout_exercises'. Each entry fails
  /// once, in this order.
  final List<String> failures = [];

  /// Every request received, such as 'GET workouts'.
  final List<String> requests = [];

  /// Runs before a list of workouts is returned. Used to slow it down.
  Future<void> Function(String userId)? beforeSelect;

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

  Future<void> _answer(HttpRequest request) async {
    final table = request.uri.pathSegments.last;
    final name = '${request.method} $table';
    final text = await utf8.decoder.bind(request).join();
    requests.add(name);

    if (failures.isNotEmpty && failures.first == name) {
      failures.removeAt(0);
      await _send(request, 400, {'message': 'fake failure', 'code': '400'});
      return;
    }

    final filters = request.uri.queryParameters;
    final body = text.isEmpty ? null : jsonDecode(text);
    final rows = table == 'workouts' ? workouts : exercises;

    if (request.method == 'GET') {
      final userId = filters['user_id']!.substring(3); // removes 'eq.'
      await beforeSelect?.call(userId);
      await _send(request, 200, _selectWorkouts(userId));
    } else if (request.method == 'POST') {
      final newRows = body is List ? body : [body];
      Map<String, dynamic> last = {};
      for (final row in newRows) {
        last = {...row, 'id': 'id${_nextId++}', 'user_id': currentUser};
        rows.add(last);
      }
      await _send(request, 201, last);
    } else if (request.method == 'PATCH') {
      final row = rows.firstWhere((row) => _matches(row, filters));
      row.addAll(body as Map<String, dynamic>);
      await _send(request, 200, row);
    } else {
      final removed = rows.where((row) => _matches(row, filters)).toList();
      for (final row in removed) {
        rows.remove(row);
        // Like "on delete cascade" in the real database
        if (table == 'workouts') {
          exercises.removeWhere((e) => e['workout_id'] == row['id']);
        }
      }
      await _send(request, 200, removed);
    }
  }

  List<Map<String, dynamic>> _selectWorkouts(String userId) {
    final result = <Map<String, dynamic>>[];
    for (final workout in workouts) {
      if (workout['user_id'] != userId) continue;
      result.add({
        ...workout,
        'workout_exercises': exercises
            .where((e) => e['workout_id'] == workout['id'])
            .toList(),
      });
    }
    result.sort((a, b) => b['workout_date'].compareTo(a['workout_date']));
    return result;
  }

  bool _matches(Map<String, dynamic> row, Map<String, String> filters) {
    for (final column in ['id', 'workout_id']) {
      final filter = filters[column];
      if (filter != null && filter != 'eq.${row[column]}') return false;
    }
    return true;
  }

  Future<void> _send(HttpRequest request, int status, Object body) async {
    request.response.statusCode = status;
    request.response.headers.contentType = ContentType.json;
    request.response.write(jsonEncode(body));
    await request.response.close();
  }
}
