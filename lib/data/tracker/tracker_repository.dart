import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tvbox_player/core/parsers/release_metadata_parser.dart';
import 'package:tvbox_player/data/local/app_database.dart';
import 'package:tvbox_player/data/local/app_settings_repository.dart';
import 'package:tvbox_player/data/local/secure_credentials_storage.dart';
import 'package:tvbox_player/data/torrent/torrent_engine_provider.dart';
import 'package:tvbox_player/data/tracker/archive_org_tracker_provider.dart';
import 'package:tvbox_player/data/tracker/configurable_tracker_provider.dart';
import 'package:tvbox_player/data/tracker/torznab_tracker_provider.dart';
import 'package:tvbox_player/data/tracker/tracker_presets.dart';
import 'package:tvbox_player/domain/models/media_item.dart';
import 'package:tvbox_player/domain/models/torrent_item.dart';
import 'package:tvbox_player/domain/models/tracker_config.dart';
import 'package:tvbox_player/domain/tracker/tracker_provider.dart';

/// Sorting strategy for search and catalog release lists.
enum TorrentSortMode { seeders, size, date, quality }

/// Provides [SecureCredentialsStorage] singleton.
final secureCredentialsStorageProvider = Provider<SecureCredentialsStorage>(
  (ref) => SecureCredentialsStorage(),
);

/// Coordinates tracker configs, provider instantiation, catalog aggregation,
/// multi-tracker search, health checks, and JSON import/export.
class TrackerRepository {
  TrackerRepository({
    required this._database,
    required this._dio,
    required this._credentialsStorage,
  });

  final AppDatabase _database;
  final Dio _dio;
  final SecureCredentialsStorage _credentialsStorage;
  Future<void>? _defaultSeeding;

  /// Ensures built-in preset configs exist when the database has zero trackers.
  Future<void> ensureDefaultsSeeded() => _defaultSeeding ??= _database
      .transaction(() async {
        if ((await _database.getAllTrackers()).isEmpty) {
          for (final preset in TrackerPresets.defaults) {
            await _database.upsertTracker(preset);
          }
        }
      })
      .catchError((Object error, StackTrace stack) {
        _defaultSeeding = null;
        Error.throwWithStackTrace(error, stack);
      });

  /// Instantiates the matching [TrackerProvider] for [config].
  TrackerProvider buildProvider(TrackerConfig config) {
    if (config.id == TrackerPresets.archiveOrgId ||
        (config.type == TrackerType.preset &&
            config.baseUrl.contains('archive.org'))) {
      return ArchiveOrgTrackerProvider(config: config, dio: _dio);
    }

    return switch (config.type) {
      TrackerType.torznab => TorznabTrackerProvider(
        config: config,
        dio: _dio,
        credentialsStorage: _credentialsStorage,
      ),
      TrackerType.customWeb ||
      TrackerType.preset => ConfigurableTrackerProvider(
        config: config,
        dio: _dio,
        credentialsStorage: _credentialsStorage,
      ),
    };
  }

  Future<List<TrackerConfig>> getTrackers() async {
    await ensureDefaultsSeeded();
    return _database.getAllTrackers();
  }

  Future<void> saveTracker(
    TrackerConfig config, {
    TrackerCredentials? credentials,
  }) async {
    await _database.transaction(() async {
      await _database.upsertTracker(config);
      if (credentials != null) {
        await _credentialsStorage.saveTrackerCredentials(
          config.id,
          credentials,
        );
      }
    });
  }

  Future<void> deleteTracker(String trackerId) async {
    await _database.deleteTracker(trackerId);
    await _credentialsStorage.deleteTrackerCredentials(trackerId);
  }

  Future<TrackerCredentials?> loadCredentials(String trackerId) =>
      _credentialsStorage.readTrackerCredentials(trackerId);

  Future<TrackerStatus> testTracker(TrackerConfig config) =>
      buildProvider(config).healthCheck();

  Future<TorrentSource> resolveTorrent(
    TorrentItem item,
    List<TrackerConfig> allTrackers,
  ) async {
    for (final tracker in allTrackers) {
      if (tracker.id == item.trackerId) {
        return buildProvider(tracker).resolveTorrent(item);
      }
    }
    return TorrentSource(magnetOrUrl: item.magnetOrUrl);
  }

  /// Fetches catalog releases from selected [trackers] and groups them into
  /// [MediaGroup] cards.
  Future<List<MediaGroup>> fetchCatalog({
    required List<TrackerConfig> trackers,
    CatalogFilter filter = const CatalogFilter(),
  }) async {
    final enabled = trackers.where((t) => t.isEnabled).toList(growable: false);
    if (enabled.isEmpty) return const <MediaGroup>[];

    final allTorrents = <TorrentItem>[];
    final metadataById = <String, MediaItem>{};

    await _forAvailableTrackers(enabled, (config) async {
      final provider = buildProvider(config);
      if (provider is ArchiveOrgTrackerProvider) {
        final result = await provider.fetchCatalogWithMetadata(filter);
        allTorrents.addAll(result.items);
        for (final media in result.mediaItems) {
          metadataById[media.id] = media;
        }
      } else {
        allTorrents.addAll(await provider.getCatalog(filter));
      }
    });

    final filtered = _applyQualityFilter(allTorrents, filter.quality);
    return groupTorrentsIntoMedia(filtered, metadataById: metadataById);
  }

  /// Searches either a single tracker or all enabled trackers in parallel.
  Future<({List<TorrentItem> torrents, List<MediaGroup> groups})> multiSearch({
    required String query,
    required List<TrackerConfig> trackers,
    String? qualityFilter,
    TorrentSortMode sortMode = TorrentSortMode.seeders,
    int page = 1,
  }) async {
    final enabled = trackers.where((t) => t.isEnabled).toList(growable: false);
    if (enabled.isEmpty) {
      return (torrents: const <TorrentItem>[], groups: const <MediaGroup>[]);
    }

    final allTorrents = <TorrentItem>[];
    final metadataById = <String, MediaItem>{};

    await _forAvailableTrackers(enabled, (config) async {
      final result = await buildProvider(config)
          .search(SearchQuery(query: query, page: page));
      allTorrents.addAll(result.items);
      for (final media in result.mediaItems) {
        metadataById[media.id] = media;
      }
    });

    final filtered = _applyQualityFilter(allTorrents, qualityFilter);
    final sorted = sortTorrents(filtered, sortMode);
    final groups = groupTorrentsIntoMedia(sorted, metadataById: metadataById);
    return (torrents: sorted, groups: groups);
  }

  Future<void> _forAvailableTrackers(
    List<TrackerConfig> trackers,
    Future<void> Function(TrackerConfig) load,
  ) async {
    final results = await Future.wait(
      trackers.map((config) async {
        try {
          await load(config);
          return true;
        } catch (_) {
          return false;
        }
      }),
    );
    if (!results.contains(true)) {
      throw StateError('All requested trackers failed');
    }
  }

  List<TorrentItem> _applyQualityFilter(
    List<TorrentItem> items,
    String? quality,
  ) {
    if (quality == null || quality.isEmpty || quality == 'all') return items;
    final lower = quality.toLowerCase();
    return items
        .where((item) {
          final q = (item.quality ?? '').toLowerCase();
          final t = item.title.toLowerCase();
          return q.contains(lower) || t.contains(lower);
        })
        .toList(growable: false);
  }

  /// Sorts [items] by seeders, size, publish date, or parsed quality.
  static List<TorrentItem> sortTorrents(
    List<TorrentItem> items,
    TorrentSortMode mode,
  ) {
    final copy = items.toList();
    copy.sort((a, b) {
      return switch (mode) {
        TorrentSortMode.seeders => b.seeders.compareTo(a.seeders),
        TorrentSortMode.size => b.sizeBytes.compareTo(a.sizeBytes),
        TorrentSortMode.date =>
          (b.publishDate ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(
            a.publishDate ?? DateTime.fromMillisecondsSinceEpoch(0),
          ),
        TorrentSortMode.quality => _qualityRank(b).compareTo(_qualityRank(a)),
      };
    });
    return copy;
  }

  static int _qualityRank(TorrentItem item) {
    final text = '${item.quality ?? ''} ${item.title}'.toLowerCase();
    if (text.contains('2160p') || text.contains('4k')) return 4;
    if (text.contains('1080')) return 3;
    if (text.contains('720')) return 2;
    if (text.contains('480')) return 1;
    return 0;
  }

  /// Groups torrent releases sharing the same clean title + year into [MediaGroup]s.
  static List<MediaGroup> groupTorrentsIntoMedia(
    List<TorrentItem> torrents, {
    Map<String, MediaItem> metadataById = const <String, MediaItem>{},
  }) {
    final grouped = <String, List<TorrentItem>>{};
    final groupTitles = <String, ParsedReleaseMetadata>{};

    for (final torrent in torrents) {
      final parsed = ReleaseMetadataParser.parseTitle(torrent.title);
      final metaKey = '${torrent.trackerId}:${torrent.id}';
      final directMeta = metadataById[metaKey];
      final key = directMeta != null
          ? metaKey
          : '${parsed.cleanTitle.toLowerCase()}_${parsed.year ?? 0}';
      grouped.putIfAbsent(key, () => <TorrentItem>[]).add(torrent);
      groupTitles.putIfAbsent(key, () => parsed);
    }

    final result = <MediaGroup>[];
    for (final entry in grouped.entries) {
      final key = entry.key;
      final list = entry.value;
      final existingMeta = metadataById[key];
      final parsed = groupTitles[key]!;
      final media =
          existingMeta ??
          MediaItem(
            id: key,
            title: parsed.cleanTitle,
            year: parsed.year,
            mediaType: parsed.season != null
                ? MediaType.series
                : MediaType.movie,
          );
      result.add(MediaGroup(media: media, torrents: list));
    }
    return result;
  }

  /// Exports tracker configurations (without secrets) as pretty JSON.
  String exportTrackersJson(List<TrackerConfig> configs) {
    return const JsonEncoder.withIndent('  ')
        .convert(configs.map((c) => c.toJson()).toList(growable: false));
  }

  /// Imports tracker configurations from a JSON array string.
  Future<int> importTrackersJson(String jsonString) async {
    final decoded = jsonDecode(jsonString);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Expected a JSON array of tracker objects');
    }
    var count = 0;
    for (final entry in decoded) {
      if (entry is! Map) continue;
      final map = entry.map((k, v) => MapEntry(k.toString(), v));
      final config = TrackerConfig.fromJson(map);
      await _database.upsertTracker(config);
      count++;
    }
    return count;
  }
}

final trackerRepositoryProvider = Provider<TrackerRepository>((ref) {
  return TrackerRepository(
    database: ref.watch(appDatabaseProvider),
    dio: ref.watch(dioProvider),
    credentialsStorage: ref.watch(secureCredentialsStorageProvider),
  );
});

/// Reactive list of configured trackers (seeded with defaults on first load).
final trackersProvider = StreamProvider<List<TrackerConfig>>((ref) async* {
  final repo = ref.watch(trackerRepositoryProvider);
  final db = ref.watch(appDatabaseProvider);
  await repo.ensureDefaultsSeeded();
  yield* db.watchAllTrackers();
});

/// Enabled trackers in the configured priority order.
final enabledTrackersProvider = Provider<List<TrackerConfig>>((ref) {
  final trackers = ref.watch(trackersProvider).value ?? const <TrackerConfig>[];
  return trackers.where((tracker) => tracker.isEnabled).toList();
});

/// User-selected tracker, falling back to the highest-priority enabled tracker.
final activeTrackerProvider = Provider<TrackerConfig?>((ref) {
  final activeIds = ref.watch(appSettingsProvider).value?.activeTrackerIds;
  final trackers = ref.watch(enabledTrackersProvider);
  for (final id in activeIds ?? const <String>[]) {
    for (final tracker in trackers) {
      if (tracker.id == id) return tracker;
    }
  }
  return trackers.firstOrNull;
});

final activeTrackerIdProvider = Provider<String?>(
  (ref) => ref.watch(activeTrackerProvider)?.id,
);
