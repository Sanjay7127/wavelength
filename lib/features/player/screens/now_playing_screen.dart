import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/song_extensions.dart';
import '../../../shared/widgets/artwork.dart';
import '../../library/providers/favorites_provider.dart';
import '../../library/widgets/add_to_playlist_sheet.dart';
import '../providers/player_provider.dart';
import '../widgets/seek_bar.dart';
import 'sleep_timer_sheet.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerProvider);
    final song = playerState.currentSong;
    final notifier = ref.read(playerProvider.notifier);
    final theme = Theme.of(context);

    if (song == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: const Center(child: Text('Nothing playing')),
      );
    }

    final isFavorite = ref.watch(
      favoritesProvider.select((ids) => ids.contains(song.id)),
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Now playing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.playlist_add_rounded),
            onPressed: () => showAddToPlaylistSheet(context, song),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'sleep':
                  showSleepTimerSheet(context);
                case 'equalizer':
                  context.push('/player/equalizer');
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'sleep',
                child: ListTile(
                  leading: Icon(Icons.bedtime_outlined),
                  title: Text('Sleep timer'),
                ),
              ),
              PopupMenuItem(
                value: 'equalizer',
                child: ListTile(
                  leading: Icon(Icons.equalizer_rounded),
                  title: Text('Equalizer'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingLg,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Hero(
                    tag: 'artwork-${song.id}',
                    child: Artwork(
                      id: song.albumId ?? song.id,
                      size: 280,
                      radius: AppConstants.cornerRadiusLg,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingXl),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              song.title,
                              style: theme.textTheme.headlineSmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              song.displayArtist,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        iconSize: 28,
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFavorite ? theme.colorScheme.primary : null,
                        ),
                        onPressed: () => ref
                            .read(favoritesProvider.notifier)
                            .toggle(song.id),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                  SeekBar(player: notifier.player),
                  const SizedBox(height: AppConstants.spacingSm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.shuffle_rounded,
                          color: playerState.shuffleEnabled
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        onPressed: notifier.toggleShuffle,
                      ),
                      IconButton(
                        iconSize: 36,
                        icon: const Icon(Icons.skip_previous_rounded),
                        onPressed: notifier.previous,
                      ),
                      _PlayPauseButton(
                        playerState: playerState,
                        notifier: notifier,
                      ),
                      IconButton(
                        iconSize: 36,
                        icon: const Icon(Icons.skip_next_rounded),
                        onPressed: notifier.next,
                      ),
                      IconButton(
                        icon: Icon(
                          switch (playerState.repeatMode) {
                            PlayerRepeatMode.off => Icons.repeat_rounded,
                            PlayerRepeatMode.all => Icons.repeat_rounded,
                            PlayerRepeatMode.one => Icons.repeat_one_rounded,
                          },
                          color: playerState.repeatMode == PlayerRepeatMode.off
                              ? theme.colorScheme.onSurfaceVariant
                              : theme.colorScheme.primary,
                        ),
                        onPressed: notifier.cyclePlayerRepeatMode,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                  TextButton.icon(
                    onPressed: () => context.push('/player/queue'),
                    icon: const Icon(Icons.queue_music_rounded),
                    label: Text('Queue · ${playerState.queue.length} songs'),
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  const _PlayPauseButton({required this.playerState, required this.notifier});

  final PlayerState playerState;
  final PlayerNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        shape: BoxShape.circle,
      ),
      child: playerState.isBuffering
          ? Padding(
              padding: const EdgeInsets.all(20),
              child: CircularProgressIndicator(
                color: theme.colorScheme.onPrimary,
              ),
            )
          : IconButton(
              iconSize: 40,
              color: theme.colorScheme.onPrimary,
              icon: Icon(
                playerState.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
              onPressed: notifier.togglePlayPause,
            ),
    );
  }
}
