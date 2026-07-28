import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../player/providers/player_provider.dart';
import '../providers/library_provider.dart';
import '../widgets/song_tile.dart';

class ArtistDetailScreen extends ConsumerWidget {
  const ArtistDetailScreen({super.key, required this.artistId});

  final int artistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = ref.watch(songsForArtistProvider(artistId));
    final artists = ref.watch(libraryProvider).artists;
    ArtistModel? artist;
    for (final a in artists) {
      if (a.id == artistId) {
        artist = a;
        break;
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(artist?.artist ?? 'Unknown artist')),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingMd),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      formatSongCount(songs.length),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: songs.isEmpty
                        ? null
                        : () =>
                              ref.read(playerProvider.notifier).playQueue(songs),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Play all'),
                  ),
                ],
              ),
            ),
          ),
          SliverList.builder(
            itemCount: songs.length,
            itemBuilder: (context, index) =>
                SongTile(song: songs[index], queueContext: songs),
          ),
        ],
      ),
    );
  }
}
