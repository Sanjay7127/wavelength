/// A user-created playlist. Song membership is stored separately in the
/// `playlist_songs` join table and resolved against the on-device library
/// by song id at read time.
class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    required this.createdAt,
    this.songCount = 0,
  });

  final int id;
  final String name;
  final DateTime createdAt;
  final int songCount;

  Playlist copyWith({String? name, int? songCount}) => Playlist(
    id: id,
    name: name ?? this.name,
    createdAt: createdAt,
    songCount: songCount ?? this.songCount,
  );

  factory Playlist.fromMap(Map<String, Object?> map) => Playlist(
    id: map['id']! as int,
    name: map['name']! as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
    songCount: (map['song_count'] as int?) ?? 0,
  );
}
