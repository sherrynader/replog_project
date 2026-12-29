import 'package:sqflite/sqflite.dart';

import '../models/weight_log.dart';

/// Keeps a copy of the weights on the phone, so they can be read without
/// internet. SQFlite saves them in a table, in one file on the phone.
class WeightStorage {
  const WeightStorage();

  /// The one helper the app uses, so the database is opened only once.
  static const instance = WeightStorage();

  static Database? _database;

  /// The open database. The first use opens it.
  Future<Database> get database async {
    return _database ??= await _open();
  }

  /// Opens the file. The first time, it also creates the table.
  Future<Database> _open() {
    return openDatabase(
      'weights.db',
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE weight_logs (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          weight_kg REAL NOT NULL,
          log_date TEXT NOT NULL
        )
      '''),
    );
  }

  /// Reads the weights of [userId], newest first.
  Future<List<WeightLog>> read(String userId) async {
    final db = await database;
    final rows = await db.query(
      'weight_logs',
      // The ? is replaced by userId, so typed text can never become SQL.
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'log_date DESC',
    );
    return [for (final row in rows) WeightLog.fromMap(row)];
  }

  /// Replaces the copy of this user with [logs], after loading from Supabase.
  Future<void> save(String userId, List<WeightLog> logs) async {
    final db = await database;

    // A transaction does everything or nothing, so the copy is never half full.
    await db.transaction((txn) async {
      // A batch sends all the rows together, which is faster for a long history
      final batch = txn.batch();
      batch.delete('weight_logs', where: 'user_id = ?', whereArgs: [userId]);
      for (final log in logs) {
        // toMap() leaves out the ids, which Supabase normally fills in
        batch.insert('weight_logs', {
          ...log.toMap(),
          'id': log.id,
          'user_id': userId,
        });
      }
      await batch.commit(noResult: true);
    });
  }
}
