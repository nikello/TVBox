import 'package:flutter/foundation.dart';

/// Playback progress record for movies and series episodes.
@immutable
class WatchProgress {
  const WatchProgress({
    required this.mediaId,
    required this.title,
    required this.positionSeconds,
    required this.durationSeconds,
    required this.updatedAt,
    this.posterUrl,
    this.torrentId,
    this.fileIndex = 0,
    this.fileName,
    this.season,
    this.episode,
  });

  final String mediaId;
  final String title;
  final String? posterUrl;
  final String? torrentId;
  final int fileIndex;
  final String? fileName;
  final int positionSeconds;
  final int durationSeconds;
  final DateTime updatedAt;
  final int? season;
  final int? episode;

  double get progressFraction {
    if (durationSeconds <= 0) return 0;
    return (positionSeconds / durationSeconds).clamp(0.0, 1.0);
  }

  WatchProgress copyWith({
    String? mediaId,
    String? title,
    String? posterUrl,
    String? torrentId,
    int? fileIndex,
    String? fileName,
    int? positionSeconds,
    int? durationSeconds,
    DateTime? updatedAt,
    int? season,
    int? episode,
  }) {
    return WatchProgress(
      mediaId: mediaId ?? this.mediaId,
      title: title ?? this.title,
      posterUrl: posterUrl ?? this.posterUrl,
      torrentId: torrentId ?? this.torrentId,
      fileIndex: fileIndex ?? this.fileIndex,
      fileName: fileName ?? this.fileName,
      positionSeconds: positionSeconds ?? this.positionSeconds,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      updatedAt: updatedAt ?? this.updatedAt,
      season: season ?? this.season,
      episode: episode ?? this.episode,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WatchProgress &&
          runtimeType == other.runtimeType &&
          mediaId == other.mediaId &&
          title == other.title &&
          posterUrl == other.posterUrl &&
          torrentId == other.torrentId &&
          fileIndex == other.fileIndex &&
          fileName == other.fileName &&
          positionSeconds == other.positionSeconds &&
          durationSeconds == other.durationSeconds &&
          updatedAt == other.updatedAt &&
          season == other.season &&
          episode == other.episode;

  @override
  int get hashCode => Object.hash(
    mediaId,
    title,
    posterUrl,
    torrentId,
    fileIndex,
    fileName,
    positionSeconds,
    durationSeconds,
    updatedAt,
    season,
    episode,
  );
}
