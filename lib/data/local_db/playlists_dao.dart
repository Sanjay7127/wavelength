import 'package:sqflite/sqflite.dart';

import '../models/playlist.dart';
import 'app_database.dart';

/// Data-access object for user-created playlists and their song membership.
class PlaylistsDao {
  Future<List<Playlist>> getAll() async {
    final db = await AppDatabase.instance;
    final rows = await db.rawQuery('''
      SELECT p.id, p.name, p.created_at, COUNT(ps.song_id) AS song_count
      FROM playlists p
      LEFT JOIN playlist_songs ps ON ps.playlist_id = p.id
      GROUP BY p.id
      ORDER BY p.created_at DESC
    ''');
    return rows.map(Playlist.fromMap).toList();
  }

  Future<Playlist> create(String name) async {
    final db = await AppDatabase.instance;
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = await db.insert('playlists', {'name': name, 'created_at': now});
    return Playlist(id: id, name: name, createdAt: DateTime.now());
  }

  Future<void> rename(int playlistId, String name) async {
    final db = await AppDatabase.instance;
    await db.update(
      'playlists',
      {'name': name},
      where: 'id = ?',
      whereArgs: [playlistId],
    );
  }

  Future<void> delete(int playlistId) async {
    final db = await AppDatabase.instance;
    final batch = db.batch();
    batch.delete(
      'playlist_songs',
      where: 'playlist_id = ?',
      whereArgs: [playlistId],
    );
    batch.delete('playlists', where: 'id = ?', whereArgs: [playlistId]);
    await batch.commit(noResult: true);
  }

  Future<List<int>> getSongIds(int playlistId) async {
    final db = await AppDatabase.instance;
    final rows = await db.query(
      'playlist_songs',
      columns: ['song_id'],
      where: 'playlist_id = ?',
      whereArgs: [playlistId],
      orderBy: 'position ASC',
    );
    return rows.map((r) => r['song_id']! as int).toList();
  }

  Future<void> addSong(int playlistId, int songId) async {
    final db = await AppDatabase.instance;
    final countResult = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM playlist_songs WHERE playlist_id = ?',
        [playlistId],
      ),
    );
    await db.insert('playlist_songs', {
      'playlist_id': playlistId,
      'song_id': songId,
      'position': countResult ?? 0,
      'added_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> removeSong(int playlistId, int songId) async {
    final db = await AppDatabase.instance;
    await db.delete(
      'playlist_songs',
      where: 'playlist_id = ? AND song_id = ?',
      whereArgs: [playlistId, songId],
    );
  }

  Future<void> reorder(int playlistId, List<int> orderedSongIds) async {
    final db = await AppDatabase.instance;
    final batch = db.batch();
    for (var i = 0; i < orderedSongIds.length; i++) {
      batch.update(
        'playlist_songs',
        {'position': i},
        where: 'playlist_id = ? AND song_id = ?',
        whereArgs: [playlistId, orderedSongIds[i]],
      );
    }
    await batch.commit(noResult: true);
  }
}
