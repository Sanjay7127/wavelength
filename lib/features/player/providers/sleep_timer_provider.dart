import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'player_provider.dart';

class SleepTimerState {
  const SleepTimerState({this.remaining, this.finishAtEndOfTrack = false});

  /// Null when no timer is running.
  final Duration? remaining;

  /// When true, the timer instead pauses at the end of the current track
  /// rather than counting down a fixed duration.
  final bool finishAtEndOfTrack;

  bool get isActive => remaining != null || finishAtEndOfTrack;
}

class SleepTimerNotifier extends Notifier<SleepTimerState> {
  Timer? _ticker;

  @override
  SleepTimerState build() {
    ref.onDispose(() => _ticker?.cancel());

    // If "finish at end of track" is active, pause as soon as the queue
    // advances to the next track rather than counting down a duration.
    ref
        .read(playerProvider.notifier)
        .player
        .currentIndexStream
        .listen((_) {
          if (state.finishAtEndOfTrack) {
            ref.read(playerProvider.notifier).player.pause();
            state = const SleepTimerState();
          }
        });

    return const SleepTimerState();
  }

  void start(Duration duration) {
    _ticker?.cancel();
    state = SleepTimerState(remaining: duration);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void finishAtEndOfTrack() {
    _ticker?.cancel();
    state = const SleepTimerState(finishAtEndOfTrack: true);
  }

  void cancel() {
    _ticker?.cancel();
    state = const SleepTimerState();
  }

  void _tick() {
    final remaining = state.remaining;
    if (remaining == null) return;
    final next = remaining - const Duration(seconds: 1);
    if (next <= Duration.zero) {
      _ticker?.cancel();
      state = const SleepTimerState();
      ref.read(playerProvider.notifier).player.pause();
      return;
    }
    state = SleepTimerState(remaining: next);
  }
}

final sleepTimerProvider =
    NotifierProvider<SleepTimerNotifier, SleepTimerState>(
      SleepTimerNotifier.new,
    );
