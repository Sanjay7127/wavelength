/// Formats a [Duration] as `m:ss`, or `h:mm:ss` once it reaches an hour.
String formatDuration(Duration duration) {
  if (duration.isNegative) return '0:00';
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = duration.inSeconds.remainder(60);
  final secondsStr = seconds.toString().padLeft(2, '0');

  if (hours > 0) {
    final minutesStr = minutes.toString().padLeft(2, '0');
    return '$hours:$minutesStr:$secondsStr';
  }
  return '$minutes:$secondsStr';
}

/// Formats a millisecond epoch timestamp as a short relative time, e.g.
/// "Just now", "5m ago", "3h ago", "2d ago".
String formatRelativeTime(DateTime time) {
  final diff = DateTime.now().difference(time);

  if (diff.inSeconds < 60) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
  if (diff.inDays < 365) return '${(diff.inDays / 30).floor()}mo ago';
  return '${(diff.inDays / 365).floor()}y ago';
}

/// Formats a song count, e.g. "1 song" / "12 songs".
String formatSongCount(int count) => count == 1 ? '1 song' : '$count songs';
