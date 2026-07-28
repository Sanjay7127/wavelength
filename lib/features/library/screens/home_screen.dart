import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/artwork.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../player/providers/player_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/history_provider.dart';
import '../providers/library_provider.dart';
import '../widgets/song_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: RefreshIndicator(
        onRefresh: () => ref.read(libraryProvider.notifier).refresh(),
        child: _buildBody(context, ref, library),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, LibraryState library) {
    if (library.isLoading && library.songs.isEmpty) {
      return const LoadingStateView(message: 'Scanning your music library…');
    }
    if (library.error != null) {
      return ErrorStateView(
        message: library.error!,
        onRetry: () => ref.read(libraryProvider.notifier).refresh(),
      );
    }
    if (library.isEmpty) {
      return EmptyStateView(
        icon: Icons.library_music_outlined,
        title: 'No music found yet',
        message:
            'Add audio files to your device storage, then pull to refresh.',
        action: FilledButton.tonal(
          onPressed: () => ref.read(libraryProvider.notifier).refresh(),
          child: const Text('Rescan library'),
        ),
      );
    }

    final recentlyPlayed = ref.watch(recentlyPlayedSongsProvider);
    final favorites = ref.watch(favoriteSongsProvider);

    return ListView(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingXl),
      children: [
        Padding(
          padding: const EdgeInsets.all(AppConstants.spacingMd),
          child: _ShuffleAllCard(songs: library.songs),
        ),
        if (recentlyPlayed.isNotEmpty) ...[
          const SectionHeader(title: 'Recently played'),
          _HorizontalSongRail(songs: recentlyPlayed),
        ],
        if (favorites.isNotEmpty) ...[
          SectionHeader(
            title: 'Favorites',
            onSeeAll: () => context.push('/favorites'),
          ),
          _HorizontalSongRail(songs: favorites),
        ],
        const SectionHeader(title: 'All songs'),
        ...library.songs
            .take(10)
            .map((song) => SongTile(song: song, queueContext: library.songs)),
      ],
    );
  }
}

class _ShuffleAllCard extends ConsumerWidget {
  const _ShuffleAllCard({required this.songs});

  final List<SongModel> songs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.cornerRadiusMd),
        onTap: () {
          final shuffled = [...songs]..shuffle(Random());
          ref.read(playerProvider.notifier).playQueue(shuffled);
        },
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingMd),
          child: Row(
            children: [
              Icon(
                Icons.shuffle_rounded,
                color: theme.colorScheme.onPrimaryContainer,
              ),
              const SizedBox(width: AppConstants.spacingMd),
              Expanded(
                child: Text(
                  'Shuffle all ${songs.length} songs',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              Icon(
                Icons.play_circle_fill_rounded,
                color: theme.colorScheme.onPrimaryContainer,
                size: 32,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HorizontalSongRail extends ConsumerWidget {
  const _HorizontalSongRail({required this.songs});

  final List<SongModel> songs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 96,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingMd),
        itemCount: songs.length,
        itemBuilder: (context, index) {
          final song = songs[index];
          return Padding(
            padding: const EdgeInsets.only(right: AppConstants.spacingSm),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppConstants.cornerRadiusSm),
              onTap: () => ref
                  .read(playerProvider.notifier)
                  .playSingle(song, context: songs),
              child: SizedBox(
                width: 76,
                child: Column(
                  children: [
                    Artwork(id: song.albumId ?? song.id, size: 72, radius: 12),
                    const SizedBox(height: 4),
                    Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
