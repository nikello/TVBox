import 'package:flutter/foundation.dart';
import 'package:tvbox_player/domain/models/media_item.dart';
import 'package:tvbox_player/domain/models/torrent_item.dart';
import 'package:tvbox_player/domain/models/tracker_config.dart';

/// Catalog feed section requested from a [TrackerProvider].
enum CatalogSection { popular, latest, movies, series }

/// Filter criteria for [TrackerProvider.getCatalog].
@immutable
class CatalogFilter {
  const CatalogFilter({
    this.section = CatalogSection.popular,
    this.genre,
    this.year,
    this.quality,
    this.page = 1,
  });

  final CatalogSection section;
  final String? genre;
  final int? year;
  final String? quality;
  final int page;
}

/// Query parameters for [TrackerProvider.search].
@immutable
class SearchQuery {
  const SearchQuery({
    required this.query,
    this.category,
    this.page = 1,
    this.limit = 40,
  });

  final String query;
  final String? category;
  final int page;
  final int limit;
}

/// Search or catalog response returned by a [TrackerProvider].
@immutable
class SearchResult {
  const SearchResult({
    required this.trackerId,
    required this.items,
    this.mediaItems = const <MediaItem>[],
    this.hasMore = false,
    this.totalCount,
  });

  final String trackerId;
  final List<TorrentItem> items;
  final List<MediaItem> mediaItems;
  final bool hasMore;
  final int? totalCount;
}

/// Resolved playback/download source for a [TorrentItem].
@immutable
class TorrentSource {
  const TorrentSource({
    required this.magnetOrUrl,
    this.isTorrentFile = false,
    this.headers = const <String, String>{},
  });

  final String magnetOrUrl;

  /// A download endpoint that supplies torrent metadata or redirects to a magnet.
  final bool isTorrentFile;
  final Map<String, String> headers;
}

/// Availability state reported by [TrackerProvider.healthCheck].
enum TrackerHealthState { online, authError, unreachable }

/// Health-check snapshot for a configured tracker.
@immutable
class TrackerStatus {
  const TrackerStatus({
    required this.trackerId,
    required this.state,
    required this.checkedAt,
    this.latencyMs,
    this.activeBaseUrl,
    this.errorMessage,
  });

  final String trackerId;
  final TrackerHealthState state;
  final DateTime checkedAt;
  final int? latencyMs;
  final String? activeBaseUrl;
  final String? errorMessage;

  bool get isOnline => state == TrackerHealthState.online;
}

/// Media card model grouping one [MediaItem] with all matching [TorrentItem]s.
@immutable
class MediaGroup {
  const MediaGroup({required this.media, required this.torrents});

  final MediaItem media;
  final List<TorrentItem> torrents;

  String? get bestQuality {
    const order = <String>['2160p', '1080p', '720p', '480p'];
    for (final q in order) {
      if (torrents.any((t) => (t.quality ?? '').contains(q))) {
        return q;
      }
    }
    return torrents.isNotEmpty ? torrents.first.quality : null;
  }

  int get maxSeeders {
    var max = 0;
    for (final t in torrents) {
      if (t.seeders > max) max = t.seeders;
    }
    return max;
  }
}

/// Unified contract for built-in presets, Torznab indexers, and custom trackers.
abstract class TrackerProvider {
  TrackerConfig get config;

  Future<List<TorrentItem>> getCatalog(CatalogFilter filter);

  Future<SearchResult> search(SearchQuery query);

  Future<TorrentSource> resolveTorrent(TorrentItem item);

  Future<TrackerStatus> healthCheck();
}
