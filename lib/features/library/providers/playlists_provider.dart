import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/local_db/playlists_dao.dart';
import '../../../data/models/playlist.dart';

final playlistsDaoProvider = Provider<PlaylistsDao>((ref) => PlaylistsDao());

class PlaylistsNotifier extends AsyncNotifier<List<Playlist>> {
  PlaylistsDao get _dao => ref.read(playlistsDaoProvider);

  @override
  Future<List<Playlist>> build() => _dao.getAll();

  Future<void> create(String name) async {
    await _dao.create(name);
    state = AsyncData(await _dao.getAll());
  }

  Future<void> rename(int playlistId, String name) async {
    await _dao.rename(playlistId, name);
    state = AsyncData(await _dao.getAll());
  }

  Future<void> delete(int playlistId) async {
    await _dao.delete(playlistId);
    state = AsyncData(await _dao.getAll());
  }

  Future<void> addSong(int playlistId, int songId) async {
    await _dao.addSong(playlistId, songId);
    state = AsyncData(await _dao.getAll());
  }

  Future<void> removeSong(int playlistId, int songId) async {
    await _dao.removeSong(playlistId, songId);
    state = AsyncData(await _dao.getAll());
  }
}

final playlistsProvider =
    AsyncNotifierProvider<PlaylistsNotifier, List<Playlist>>(
      PlaylistsNotifier.new,
    );

/// Ordered song ids for a single playlist; re-fetched whenever
/// [playlistsProvider] changes so additions/removals show up immediately.
final playlistSongIdsProvider = FutureProvider.family<List<int>, int>((
  ref,
  playlistId,
) {
  ref.watch(playlistsProvider);
  return ref.read(playlistsDaoProvider).getSongIds(playlistId);
});
