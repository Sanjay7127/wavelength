import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/artwork.dart';
import '../../player/providers/player_provider.dart';
import '../providers/library_provider.dart';
import '../widgets/song_tile.dart';

class AlbumDetailScreen extends ConsumerWidget {
  const AlbumDetailScreen({super.key, required this.albumId});

  final int albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = ref.watch(songsForAlbumProvider(albumId));
    final albums = ref.watch(libraryProvider).albums;
    AlbumModel? album;
    for (final a in albums) {
      if (a.id == albumId) {
        album = a;
        break;
      }
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spacingLg,
                  80,
                  AppConstants.spacingLg,
                  AppConstants.spacingMd,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Artwork(
                      id: albumId,
                      type: ArtworkType.ALBUM,
                      size: 160,
                      radius: AppConstants.cornerRadiusLg,
                    ),
                    const SizedBox(height: AppConstants.spacingMd),
                    Text(
                      album?.album ?? 'Unknown album',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${album?.artist ?? 'Unknown artist'} · '
                      '${formatSongCount(songs.length)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingMd),
              child: FilledButton.icon(
                onPressed: songs.isEmpty
                    ? null
                    : () => ref.read(playerProvider.notifier).playQueue(songs),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Play album'),
              ),
            ),
          ),
          SliverList.builder(
            itemCount: songs.length,
            itemBuilder: (context, index) => SongTile(
              song: songs[index],
              queueContext: songs,
              trailingIndex: index,
            ),
          ),
        ],
      ),
    );
  }
}
