import 'package:sqflite/sqflite.dart';

import 'app_database.dart';

/// Data-access object for the user's favorited songs.
class FavoritesDao {
  Future<Set<int>> getAllIds() async {
    final db = await AppDatabase.instance;
    final rows = await db.query('favorites', columns: ['song_id']);
    return rows.map((r) => r['song_id']! as int).toSet();
  }

  Future<void> add(int songId) async {
    final db = await AppDatabase.instance;
    await db.insert('favorites', {
      'song_id': songId,
      'added_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> remove(int songId) async {
    final db = await AppDatabase.instance;
    await db.delete('favorites', where: 'song_id = ?', whereArgs: [songId]);
  }
}
