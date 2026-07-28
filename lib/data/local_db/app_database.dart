import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Owns the single sqflite connection used for everything Wavelength needs
/// to remember locally: playlists, favorites, and recently-played history.
///
/// This never stores audio or metadata scraped from the network -- only
/// references (song ids from MediaStore) to files already on the device.
class AppDatabase {
  AppDatabase._();

  static Database? _db;

  static Future<Database> get instance async {
    final existing = _db;
    if (existing != null) return existing;
    final opened = await _open();
    _db = opened;
    return opened;
  }

  static Future<Database> _open() async {
    final directory = await getApplicationSupportDirectory();
    final path = p.join(directory.path, 'wavelength.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE playlists (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE playlist_songs (
            playlist_id INTEGER NOT NULL,
            song_id INTEGER NOT NULL,
            position INTEGER NOT NULL,
            added_at INTEGER NOT NULL,
            PRIMARY KEY (playlist_id, song_id),
            FOREIGN KEY (playlist_id) REFERENCES playlists (id)
              ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE favorites (
            song_id INTEGER PRIMARY KEY,
            added_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            song_id INTEGER NOT NULL,
            played_at INTEGER NOT NULL
          )
        ''');

        await db.execute(
          'CREATE INDEX idx_history_played_at ON history (played_at DESC)',
        );
      },
    );
  }
}
