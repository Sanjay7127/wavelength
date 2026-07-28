import '../../core/constants/app_constants.dart';
import 'app_database.dart';

/// Data-access object for the recently-played log. Records song ids in
/// play order and only ever keeps the most recent [AppConstants
/// .recentlyPlayedLimit] entries.
class HistoryDao {
  Future<void> recordPlay(int songId) async {
    final db = await AppDatabase.instance;
    await db.insert('history', {
      'song_id': songId,
      'played_at': DateTime.now().millisecondsSinceEpoch,
    });

    await db.delete(
      'history',
      where: '''
        id NOT IN (
          SELECT id FROM history ORDER BY played_at DESC LIMIT ?
        )
      ''',
      whereArgs: [AppConstants.recentlyPlayedLimit],
    );
  }

  /// Returns song ids most-recently-played first, without duplicates.
  Future<List<int>> getRecentSongIds({int limit = 20}) async {
    final db = await AppDatabase.instance;
    final rows = await db.rawQuery(
      '''
      SELECT song_id, MAX(played_at) AS played_at
      FROM history
      GROUP BY song_id
      ORDER BY played_at DESC
      LIMIT ?
    ''',
      [limit],
    );
    return rows.map((r) => r['song_id']! as int).toList();
  }

  Future<void> clear() async {
    final db = await AppDatabase.instance;
    await db.delete('history');
  }
}
