import 'package:on_audio_query/on_audio_query.dart';

/// Display helpers layered on top of [SongModel] so screens don't scatter
/// null-fallback logic for the (fairly common) tags MediaStore can't fill
/// in, such as a missing artist or album name.
extension SongDisplay on SongModel {
  String get displayArtist =>
      (artist == null || artist!.isEmpty || artist == '<unknown>')
      ? 'Unknown artist'
      : artist!;

  String get displayAlbum =>
      (album == null || album!.isEmpty) ? 'Unknown album' : album!;

  Duration get durationOrZero => Duration(milliseconds: duration ?? 0);
}
