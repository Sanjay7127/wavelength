import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/artwork.dart';
import '../../../shared/widgets/state_views.dart';
import '../providers/library_provider.dart';
import '../widgets/song_tile.dart';

/// Searches the on-device library only -- there is nothing to search
/// online, by design.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(libraryProvider);
    final query = _query.trim().toLowerCase();

    final songs = query.isEmpty
        ? const <SongModel>[]
        : library.songs
              .where(
                (s) =>
                    s.title.toLowerCase().contains(query) ||
                    s.displayArtistLower.contains(query),
              )
              .toList();

    final albums = query.isEmpty
        ? const <AlbumModel>[]
        : library.albums
              .where((a) => a.album.toLowerCase().contains(query))
              .toList();

    final artists = query.isEmpty
        ? const <ArtistModel>[]
        : library.artists
              .where((a) => a.artist.toLowerCase().contains(query))
              .toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search your library',
            border: InputBorder.none,
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
      ),
      body: query.isEmpty
          ? const EmptyStateView(
              icon: Icons.search_rounded,
              title: 'Search songs, albums, and artists',
              message: 'Everything here lives on your device.',
            )
          : (songs.isEmpty && albums.isEmpty && artists.isEmpty)
          ? const EmptyStateView(
              icon: Icons.search_off_rounded,
              title: 'No matches',
            )
          : ListView(
              children: [
                for (final artist in artists.take(5))
                  ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person_rounded)),
                    title: Text(artist.artist),
                    subtitle: const Text('Artist'),
                    onTap: () => context.push('/artist/${artist.id}'),
                  ),
                for (final album in albums.take(5))
                  ListTile(
                    leading: Artwork(
                      id: album.id,
                      type: ArtworkType.ALBUM,
                      size: 44,
                    ),
                    title: Text(album.album),
                    subtitle: const Text('Album'),
                    onTap: () => context.push('/album/${album.id}'),
                  ),
                if (songs.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppConstants.spacingMd,
                      AppConstants.spacingMd,
                      AppConstants.spacingMd,
                      0,
                    ),
                    child: Text('Songs'),
                  ),
                for (final song in songs)
                  SongTile(song: song, queueContext: songs),
              ],
            ),
    );
  }
}

extension on SongModel {
  String get displayArtistLower => (artist ?? '').toLowerCase();
}
