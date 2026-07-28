import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

/// Single shared [OnAudioQuery] instance -- this is the only thing in the
/// app that reads from the device's MediaStore, and it only ever reads
/// files that already exist locally. It never touches the network.
final onAudioQueryProvider = Provider<OnAudioQuery>((ref) => OnAudioQuery());

enum LibraryPermission { unknown, granted, denied }

class LibraryState {
  const LibraryState({
    this.permission = LibraryPermission.unknown,
    this.isLoading = false,
    this.songs = const [],
    this.albums = const [],
    this.artists = const [],
    this.error,
  });

  final LibraryPermission permission;
  final bool isLoading;
  final List<SongModel> songs;
  final List<AlbumModel> albums;
  final List<ArtistModel> artists;
  final String? error;

  bool get isEmpty => songs.isEmpty;

  LibraryState copyWith({
    LibraryPermission? permission,
    bool? isLoading,
    List<SongModel>? songs,
    List<AlbumModel>? albums,
    List<ArtistModel>? artists,
    String? error,
  }) => LibraryState(
    permission: permission ?? this.permission,
    isLoading: isLoading ?? this.isLoading,
    songs: songs ?? this.songs,
    albums: albums ?? this.albums,
    artists: artists ?? this.artists,
    error: error,
  );
}

/// Scans the on-device audio library via MediaStore. This is the only
/// "acquisition" path in Wavelength: it lists files the user already has,
/// it never downloads anything.
class LibraryNotifier extends Notifier<LibraryState> {
  @override
  LibraryState build() => const LibraryState();

  OnAudioQuery get _query => ref.read(onAudioQueryProvider);

  /// Call once when the app shell first mounts.
  Future<void> initialize() async {
    if (state.permission != LibraryPermission.unknown) return;
    await _checkPermissionAndLoad();
  }

  Future<void> requestPermission() async {
    state = state.copyWith(isLoading: true);
    final granted = await _query.permissionsRequest();
    if (!granted) {
      state = state.copyWith(
        permission: LibraryPermission.denied,
        isLoading: false,
      );
      return;
    }
    await _load();
  }

  Future<void> refresh() async {
    if (state.permission != LibraryPermission.granted) return;
    await _load();
  }

  Future<void> _checkPermissionAndLoad() async {
    state = state.copyWith(isLoading: true);
    final granted = await _query.permissionsStatus();
    if (!granted) {
      state = state.copyWith(
        permission: LibraryPermission.denied,
        isLoading: false,
      );
      return;
    }
    await _load();
  }

  Future<void> _load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _query.querySongs(
          sortType: SongSortType.DISPLAY_NAME,
          orderType: OrderType.ASC_OR_SMALLER,
          uriType: UriType.EXTERNAL,
        ),
        _query.queryAlbums(),
        _query.queryArtists(),
      ]);

      state = state.copyWith(
        permission: LibraryPermission.granted,
        isLoading: false,
        songs: results[0] as List<SongModel>,
        albums: results[1] as List<AlbumModel>,
        artists: results[2] as List<ArtistModel>,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Could not read your music library: $e',
      );
    }
  }
}

final libraryProvider = NotifierProvider<LibraryNotifier, LibraryState>(
  LibraryNotifier.new,
);

/// Songs belonging to a given album id, in track order.
final songsForAlbumProvider = Provider.family<List<SongModel>, int>((
  ref,
  albumId,
) {
  final songs = ref.watch(libraryProvider).songs;
  final filtered = songs.where((s) => s.albumId == albumId).toList()
    ..sort((a, b) => (a.track ?? 0).compareTo(b.track ?? 0));
  return filtered;
});

/// Songs belonging to a given artist id.
final songsForArtistProvider = Provider.family<List<SongModel>, int>((
  ref,
  artistId,
) {
  final songs = ref.watch(libraryProvider).songs;
  return songs.where((s) => s.artistId == artistId).toList();
});

/// Resolves a single song by id, if it's still in the library.
final songByIdProvider = Provider.family<SongModel?, int>((ref, id) {
  final songs = ref.watch(libraryProvider).songs;
  for (final song in songs) {
    if (song.id == id) return song;
  }
  return null;
});
