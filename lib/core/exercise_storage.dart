import 'package:sqflite/sqflite.dart';

import '../models/exercise.dart';

/// Keeps a copy of the exercises on the phone, so the list opens without
/// internet. SQFlite saves them in a table, in one file on the phone.
class ExerciseStorage {
  const ExerciseStorage();

  /// Opens the file. The first time, it also creates the table.
  Future<Database> _open() {
    return openDatabase(
      'exercises.db',
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE exercises (
          id TEXT PRIMARY KEY,
          user_id TEXT,
          name TEXT NOT NULL,
          muscle_group TEXT NOT NULL,
          equipment TEXT,
          instructions TEXT,
          video_url TEXT,
          image_url TEXT,
          description TEXT,
          difficulty TEXT,
          is_archived INTEGER NOT NULL
        )
      '''),
    );
  }

  /// Reads the starter exercises and the ones [userId] added, from A to Z.
  Future<List<Exercise>> read(String userId) async {
    final db = await _open();
    final rows = await db.query(
      'exercises',
      // The ? is replaced by userId, so typed text can never become SQL.
      where: 'user_id IS NULL OR user_id = ?',
      whereArgs: [userId],
      orderBy: 'name COLLATE NOCASE', // small and capital letters are equal
    );

    return [
      for (final row in rows)
        // SQLite has no true or false, so they are saved as 1 and 0.
        Exercise.fromMap({...row, 'is_archived': row['is_archived'] == 1}),
    ];
  }

  /// Adds one exercise to the table.
  Future<void> add(Exercise exercise) async {
    final db = await _open();
    await db.insert('exercises', _toRow(exercise));
  }

  /// Changes the row that has the same id as [exercise].
  Future<void> update(Exercise exercise) async {
    final db = await _open();
    await db.update(
      'exercises',
      _toRow(exercise),
      where: 'id = ?',
      whereArgs: [exercise.id],
    );
  }

  /// Deletes the row with this [id].
  Future<void> delete(String id) async {
    final db = await _open();
    await db.delete('exercises', where: 'id = ?', whereArgs: [id]);
  }

  /// Replaces the copy of this user with [exercises], after loading from
  /// Supabase. The exercises of another account on this phone are kept.
  Future<void> save(String userId, List<Exercise> exercises) async {
    final db = await _open();

    // A transaction does everything or nothing, so the copy is never half full.
    await db.transaction((txn) async {
      await txn.delete(
        'exercises',
        where: 'user_id IS NULL OR user_id = ?',
        whereArgs: [userId],
      );
      for (final exercise in exercises) {
        await txn.insert('exercises', _toRow(exercise));
      }
    });
  }

  /// toMap() has only what a user can change, so the rest is added here.
  Map<String, Object?> _toRow(Exercise exercise) {
    return {
      ...exercise.toMap(),
      'id': exercise.id,
      'user_id': exercise.userId,
      'video_url': exercise.videoUrl,
      'image_url': exercise.imageUrl,
      'description': exercise.description,
      'difficulty': exercise.difficulty,
      'is_archived': exercise.isArchived ? 1 : 0,
    };
  }
}
