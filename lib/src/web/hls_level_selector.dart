/// A quality level of an HLS stream.
typedef HlsLevelInfo = ({int? width, int? height, int? bitrate});

/// Index of the level that fits the requested track, or -1 (automatic quality) when nothing was
/// requested or no level has the requested height.
int selectHlsLevel(List<HlsLevelInfo> levels, {int? width, int? height, int? bitrate}) {
  final bool hasSize = (height ?? 0) > 0;
  final bool hasBitrate = (bitrate ?? 0) > 0;
  if (!hasSize && !hasBitrate) {
    return -1;
  }
  int best = -1;
  int bestDistance = 0;
  for (int index = 0; index < levels.length; index++) {
    final HlsLevelInfo level = levels[index];
    if (hasSize && level.height != height) {
      continue;
    }
    if (hasSize && (width ?? 0) > 0 && level.width != width) {
      continue;
    }
    final int distance = hasBitrate ? ((level.bitrate ?? 0) - bitrate!).abs() : 0;
    if (best == -1 || distance < bestDistance) {
      best = index;
      bestDistance = distance;
    }
  }
  return best;
}
