import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../../data/models/song_extensions.dart';
import '../../library/providers/history_provider.dart';

enum PlayerRepeatMode { off, one, all }

class PlayerState {
  const PlayerState({
    this.queue = const [],
    this.currentIndex = -1,
    this.isPlaying = false,
    this.isBuffering = false,
    this.shuffleEnabled = false,
    this.repeatMode = PlayerRepeatMode.off,
  });

  final List<SongModel> queue;
  final int currentIndex;
  final bool isPlaying;
  final bool isBuffering;
  final bool shuffleEnabled;
  final PlayerRepeatMode repeatMode;

  SongModel? get currentSong =>
      (currentIndex >= 0 && currentIndex < queue.length)
      ? queue[currentIndex]
      : null;

  bool get hasQueue => queue.isNotEmpty;

  PlayerState copyWith({
    List<SongModel>? queue,
    int? currentIndex,
    bool? isPlaying,
    bool? isBuffering,
    bool? shuffleEnabled,
    PlayerRepeatMode? repeatMode,
  }) => PlayerState(
    queue: queue ?? this.queue,
    currentIndex: currentIndex ?? this.currentIndex,
    isPlaying: isPlaying ?? this.isPlaying,
    isBuffering: isBuffering ?? this.isBuffering,
    shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
    repeatMode: repeatMode ?? this.repeatMode,
  );
}

/// Owns the single [AudioPlayer] instance and exposes a coarse, Riverpod
/// friendly [PlayerState]. High-frequency position updates deliberately
/// live outside this state (see [PlayerNotifier.player].positionStream) so
/// that a moving seek bar doesn't rebuild every screen watching playback.
class PlayerNotifier extends Notifier<PlayerState> {
  late final AudioPlayer player;
  late final AndroidEqualizer equalizer;
  int? _lastRecordedSongId;

  @override
  PlayerState build() {
    equalizer = AndroidEqualizer();
    player = AudioPlayer(
      audioPipeline: AudioPipeline(androidAudioEffects: [equalizer]),
    );

    player.playingStream.listen((playing) {
      state = state.copyWith(isPlaying: playing);
    });

    player.playerStateStream.listen((playerState) {
      state = state.copyWith(
        isBuffering:
            playerState.processingState == ProcessingState.loading ||
            playerState.processingState == ProcessingState.buffering,
      );
    });

    player.currentIndexStream.listen((index) {
      if (index == null) return;
      state = state.copyWith(currentIndex: index);
      _maybeRecordHistory();
    });

    player.shuffleModeEnabledStream.listen((enabled) {
      state = state.copyWith(shuffleEnabled: enabled);
    });

    player.loopModeStream.listen((mode) {
      state = state.copyWith(repeatMode: _fromLoopMode(mode));
    });

    ref.onDispose(player.dispose);

    return const PlayerState();
  }

  Future<void> playQueue(List<SongModel> songs, {int startIndex = 0}) async {
    if (songs.isEmpty) return;
    final sources = songs.map(_toAudioSource).toList();
    await player.setAudioSources(sources, initialIndex: startIndex);
    state = state.copyWith(queue: songs, currentIndex: startIndex);
    _lastRecordedSongId = null;
    await player.play();
  }

  Future<void> playSingle(SongModel song, {List<SongModel>? context}) {
    final queue = context ?? [song];
    final index = queue.indexWhere((s) => s.id == song.id);
    return playQueue(queue, startIndex: index < 0 ? 0 : index);
  }

  Future<void> togglePlayPause() =>
      player.playing ? player.pause() : player.play();

  Future<void> seek(Duration position) => player.seek(position);

  Future<void> next() => player.hasNext ? player.seekToNext() : Future.value();

  Future<void> previous() {
    // Restart the current track if we're more than a few seconds in,
    // otherwise behave like a "previous" button.
    if (player.position > const Duration(seconds: 3) || !player.hasPrevious) {
      return player.seek(Duration.zero);
    }
    return player.seekToPrevious();
  }

  Future<void> toggleShuffle() =>
      player.setShuffleModeEnabled(!state.shuffleEnabled);

  Future<void> cyclePlayerRepeatMode() {
    final next = switch (state.repeatMode) {
      PlayerRepeatMode.off => PlayerRepeatMode.all,
      PlayerRepeatMode.all => PlayerRepeatMode.one,
      PlayerRepeatMode.one => PlayerRepeatMode.off,
    };
    return player.setLoopMode(_toLoopMode(next));
  }

  Future<void> addToQueueEnd(SongModel song) async {
    await player.addAudioSource(_toAudioSource(song));
    state = state.copyWith(queue: [...state.queue, song]);
  }

  Future<void> playNext(SongModel song) async {
    final insertAt = state.currentIndex + 1;
    await player.insertAudioSource(insertAt, _toAudioSource(song));
    final queue = [...state.queue]..insert(insertAt, song);
    state = state.copyWith(queue: queue);
  }

  Future<void> removeFromQueue(int index) async {
    await player.removeAudioSourceAt(index);
    final queue = [...state.queue]..removeAt(index);
    state = state.copyWith(queue: queue);
  }

  Future<void> jumpToQueueIndex(int index) => player.seek(Duration.zero, index: index);

  Future<void> moveInQueue(int oldIndex, int newIndex) async {
    await player.moveAudioSource(oldIndex, newIndex);
    final queue = [...state.queue];
    final item = queue.removeAt(oldIndex);
    queue.insert(newIndex, item);
    state = state.copyWith(queue: queue);
  }

  AudioSource _toAudioSource(SongModel song) => AudioSource.uri(
    Uri.parse(song.uri ?? Uri.file(song.data).toString()),
    tag: MediaItem(
      id: song.id.toString(),
      title: song.title,
      artist: song.displayArtist,
      album: song.displayAlbum,
      duration: song.durationOrZero,
      artUri: Uri.parse('content://media/external/audio/albumart/${song.albumId}'),
    ),
  );

  void _maybeRecordHistory() {
    final song = state.currentSong;
    if (song == null || song.id == _lastRecordedSongId) return;
    _lastRecordedSongId = song.id;
    ref.read(recentlyPlayedProvider.notifier).recordPlay(song.id);
  }

  PlayerRepeatMode _fromLoopMode(LoopMode mode) => switch (mode) {
    LoopMode.off => PlayerRepeatMode.off,
    LoopMode.one => PlayerRepeatMode.one,
    LoopMode.all => PlayerRepeatMode.all,
  };

  LoopMode _toLoopMode(PlayerRepeatMode mode) => switch (mode) {
    PlayerRepeatMode.off => LoopMode.off,
    PlayerRepeatMode.one => LoopMode.one,
    PlayerRepeatMode.all => LoopMode.all,
  };
}

final playerProvider = NotifierProvider<PlayerNotifier, PlayerState>(
  PlayerNotifier.new,
);
