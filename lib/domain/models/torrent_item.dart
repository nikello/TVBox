import 'package:flutter/foundation.dart';

/// Torrent release item returned by a tracker provider.
@immutable
class TorrentItem {
  const TorrentItem({
    required this.id,
    required this.trackerId,
    required this.title,
    required this.magnetOrUrl,
    this.sizeBytes = 0,
    this.seeders = 0,
    this.peers = 0,
    this.quality,
    this.audioTracks = const <String>[],
    this.publishDate,
    this.detailsUrl,
  });

  factory TorrentItem.fromJson(Map<String, dynamic> json) {
    final rawAudio = json['audioTracks'] as List<dynamic>? ?? const <dynamic>[];
    final publishDateRaw = json['publishDate'] as String?;

    return TorrentItem(
      id: json['id'] as String,
      trackerId: json['trackerId'] as String,
      title: json['title'] as String,
      magnetOrUrl: json['magnetOrUrl'] as String,
      sizeBytes: json['sizeBytes'] as int? ?? 0,
      seeders: json['seeders'] as int? ?? 0,
      peers: json['peers'] as int? ?? 0,
      quality: json['quality'] as String?,
      audioTracks: rawAudio.map((e) => e.toString()).toList(growable: false),
      publishDate: publishDateRaw != null
          ? DateTime.tryParse(publishDateRaw)
          : null,
      detailsUrl: json['detailsUrl'] as String?,
    );
  }

  final String id;
  final String trackerId;
  final String title;
  final String magnetOrUrl;
  final int sizeBytes;
  final int seeders;
  final int peers;
  final String? quality;
  final List<String> audioTracks;
  final DateTime? publishDate;
  final String? detailsUrl;

  TorrentItem copyWith({
    String? id,
    String? trackerId,
    String? title,
    String? magnetOrUrl,
    int? sizeBytes,
    int? seeders,
    int? peers,
    String? quality,
    List<String>? audioTracks,
    DateTime? publishDate,
    String? detailsUrl,
  }) {
    return TorrentItem(
      id: id ?? this.id,
      trackerId: trackerId ?? this.trackerId,
      title: title ?? this.title,
      magnetOrUrl: magnetOrUrl ?? this.magnetOrUrl,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      seeders: seeders ?? this.seeders,
      peers: peers ?? this.peers,
      quality: quality ?? this.quality,
      audioTracks: audioTracks ?? this.audioTracks,
      publishDate: publishDate ?? this.publishDate,
      detailsUrl: detailsUrl ?? this.detailsUrl,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'trackerId': trackerId,
    'title': title,
    'magnetOrUrl': magnetOrUrl,
    'sizeBytes': sizeBytes,
    'seeders': seeders,
    'peers': peers,
    if (quality != null) 'quality': quality,
    'audioTracks': audioTracks,
    if (publishDate != null) 'publishDate': publishDate!.toIso8601String(),
    if (detailsUrl != null) 'detailsUrl': detailsUrl,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TorrentItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          trackerId == other.trackerId &&
          title == other.title &&
          magnetOrUrl == other.magnetOrUrl &&
          sizeBytes == other.sizeBytes &&
          seeders == other.seeders &&
          peers == other.peers &&
          quality == other.quality &&
          listEquals(audioTracks, other.audioTracks) &&
          publishDate == other.publishDate &&
          detailsUrl == other.detailsUrl;

  @override
  int get hashCode => Object.hash(
    id,
    trackerId,
    title,
    magnetOrUrl,
    sizeBytes,
    seeders,
    peers,
    quality,
    Object.hashAll(audioTracks),
    publishDate,
    detailsUrl,
  );
}
