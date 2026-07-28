import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../../data/local_db/history_dao.dart';
import 'library_provider.dart';

final historyDaoProvider = Provider<HistoryDao>((ref) => HistoryDao());

class RecentlyPlayedNotifier extends AsyncNotifier<List<int>> {
  HistoryDao get _dao => ref.read(historyDaoProvider);

  @override
  Future<List<int>> build() => _dao.getRecentSongIds();

  Future<void> recordPlay(int songId) async {
    await _dao.recordPlay(songId);
    state = AsyncData(await _dao.getRecentSongIds());
  }

  Future<void> clear() async {
    await _dao.clear();
    state = const AsyncData([]);
  }
}

final recentlyPlayedProvider =
    AsyncNotifierProvider<RecentlyPlayedNotifier, List<int>>(
      RecentlyPlayedNotifier.new,
    );

/// Recently played songs resolved against the current library.
final recentlyPlayedSongsProvider = Provider<List<SongModel>>((ref) {
  final ids = ref.watch(recentlyPlayedProvider).valueOrNull ?? const [];
  final songsById = {for (final s in ref.watch(libraryProvider).songs) s.id: s};
  return [for (final id in ids) if (songsById[id] != null) songsById[id]!];
});
