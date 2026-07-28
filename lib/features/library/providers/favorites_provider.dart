import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../../data/local_db/favorites_dao.dart';
import 'library_provider.dart';

final favoritesDaoProvider = Provider<FavoritesDao>((ref) => FavoritesDao());

/// The set of favorited song ids, kept in sync with the local database.
class FavoritesNotifier extends Notifier<Set<int>> {
  @override
  Set<int> build() {
    _load();
    return const {};
  }

  FavoritesDao get _dao => ref.read(favoritesDaoProvider);

  Future<void> _load() async {
    state = await _dao.getAllIds();
  }

  Future<void> toggle(int songId) async {
    final isFavorite = state.contains(songId);
    state = isFavorite
        ? ({...state}..remove(songId))
        : ({...state}..add(songId));

    if (isFavorite) {
      await _dao.remove(songId);
    } else {
      await _dao.add(songId);
    }
  }

  bool isFavorite(int songId) => state.contains(songId);
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, Set<int>>(
  FavoritesNotifier.new,
);

/// Favorited songs resolved against the current library, most-recently
/// favorited isn't tracked here -- shown in library order.
final favoriteSongsProvider = Provider<List<SongModel>>((ref) {
  final favoriteIds = ref.watch(favoritesProvider);
  final songs = ref.watch(libraryProvider).songs;
  return songs.where((s) => favoriteIds.contains(s.id)).toList();
});
