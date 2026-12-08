import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:tvbox_player/domain/models/app_settings.dart';
import 'package:tvbox_player/domain/models/media_item.dart';
import 'package:tvbox_player/domain/models/tracker_config.dart';
import 'package:tvbox_player/domain/models/watch_progress.dart';

part 'app_database.g.dart';

/// Persisted tracker configurations (secrets are stored in SecureStorage).
@DataClassName('TrackerConfigRow')
class TrackerConfigs extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get baseUrl => text()();
  TextColumn get mirrorsJson => text().withDefault(const Constant('[]'))();
  TextColumn get type => text().withDefault(const Constant('preset'))();
  TextColumn get authConfigJson => text().withDefault(const Constant('{}'))();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  TextColumn get language => text().withDefault(const Constant('ru'))();
  TextColumn get categoriesJson => text().withDefault(const Constant('[]'))();
  IntColumn get rateLimitMs => integer().withDefault(const Constant(500))();
  IntColumn get timeoutMs => integer().withDefault(const Constant(10000))();
  TextColumn get searchUrlTemplate => text().nullable()();
  TextColumn get selectorsJson => text().withDefault(const Constant('{}'))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Recent search queries for quick selection on TV.
@DataClassName('SearchHistoryRow')
class SearchHistoryEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get query => text()();
  TextColumn get trackerId => text().nullable()();
  DateTimeColumn get searchedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Watch history and playback resume positions.
@DataClassName('WatchProgressRow')
class WatchProgressEntries extends Table {
  TextColumn get mediaId => text()();
  TextColumn get title => text()();
  TextColumn get posterUrl => text().nullable()();
  TextColumn get torrentId => text().nullable()();
  IntColumn get fileIndex => integer().withDefault(const Constant(0))();
  TextColumn get fileName => text().nullable()();
  IntColumn get positionSeconds => integer().withDefault(const Constant(0))();
  IntColumn get durationSeconds => integer().withDefault(const Constant(0))();
  IntColumn get season => integer().nullable()();
  IntColumn get episode => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{mediaId};
}

/// User favorites / bookmarks.
@DataClassName('FavoriteRow')
class FavoriteEntries extends Table {
  TextColumn get mediaId => text()();
  TextColumn get mediaJson => text()();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{mediaId};
}

/// Single-row JSON persistence for [AppSettings].
@DataClassName('AppSettingsRow')
class AppSettingsEntries extends Table {
  IntColumn get id => integer()();
  TextColumn get settingsJson => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DriftDatabase(
  tables: <Type>[
    TrackerConfigs,
    SearchHistoryEntries,
    WatchProgressEntries,
    FavoriteEntries,
    AppSettingsEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? _openDefaultConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openDefaultConnection() {
    return driftDatabase(name: 'tvbox_player');
  }

  // ---------------------------------------------------------------------------
  // AppSettings
  // ---------------------------------------------------------------------------

  Future<AppSettings> loadSettings() async {
    final row = await (select(
      appSettingsEntries,
    )..where((tbl) => tbl.id.equals(1))).getSingleOrNull();
    if (row == null) return const AppSettings();
    final decoded = jsonDecode(row.settingsJson) as Map<String, dynamic>;
    return AppSettings.fromJson(decoded);
  }

  Stream<AppSettings> watchSettings() {
    return (select(
      appSettingsEntries,
    )..where((tbl) => tbl.id.equals(1))).watchSingleOrNull().map((row) {
      if (row == null) return const AppSettings();
      final decoded = jsonDecode(row.settingsJson) as Map<String, dynamic>;
      return AppSettings.fromJson(decoded);
    });
  }

  Future<void> saveSettings(AppSettings settings) async {
    await into(appSettingsEntries).insertOnConflictUpdate(
      AppSettingsEntriesCompanion.insert(
        id: const Value<int>(1),
        settingsJson: jsonEncode(settings.toJson()),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TrackerConfigs
  // ---------------------------------------------------------------------------

  Future<List<TrackerConfig>> getAllTrackers() async {
    final rows =
        await (select(trackerConfigs)
              ..orderBy(<OrderingTerm Function(TrackerConfigs)>[
                (t) => OrderingTerm.desc(t.priority),
                (t) => OrderingTerm.asc(t.name),
              ]))
            .get();
    return rows.map(_mapRowToTrackerConfig).toList(growable: false);
  }

  Stream<List<TrackerConfig>> watchAllTrackers() {
    return (select(trackerConfigs)
          ..orderBy(<OrderingTerm Function(TrackerConfigs)>[
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .watch()
        .map(
          (rows) => rows.map(_mapRowToTrackerConfig).toList(growable: false),
        );
  }

  Future<void> upsertTracker(TrackerConfig config) async {
    await into(trackerConfigs).insertOnConflictUpdate(
      TrackerConfigsCompanion.insert(
        id: config.id,
        name: config.name,
        baseUrl: config.baseUrl,
        mirrorsJson: Value<String>(jsonEncode(config.mirrors)),
        type: Value<String>(config.type.name),
        authConfigJson: Value<String>(jsonEncode(config.authConfig.toJson())),
        isEnabled: Value<bool>(config.isEnabled),
        priority: Value<int>(config.priority),
        language: Value<String>(config.language),
        categoriesJson: Value<String>(jsonEncode(config.categories)),
        rateLimitMs: Value<int>(config.rateLimitMs),
        timeoutMs: Value<int>(config.timeoutMs),
        searchUrlTemplate: Value<String?>(config.searchUrlTemplate),
        selectorsJson: Value<String>(jsonEncode(config.selectors)),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  Future<int> deleteTracker(String id) {
    return (delete(trackerConfigs)..where((t) => t.id.equals(id))).go();
  }

  TrackerConfig _mapRowToTrackerConfig(TrackerConfigRow row) {
    final mirrors = (jsonDecode(row.mirrorsJson) as List<dynamic>)
        .map((e) => e.toString())
        .toList(growable: false);
    final categories = (jsonDecode(row.categoriesJson) as List<dynamic>)
        .map((e) => e.toString())
        .toList(growable: false);
    final authJson = jsonDecode(row.authConfigJson) as Map<String, dynamic>;
    final selectorsRaw = jsonDecode(row.selectorsJson) as Map<String, dynamic>;

    final type = TrackerType.values.firstWhere(
      (v) => v.name == row.type,
      orElse: () => TrackerType.preset,
    );

    return TrackerConfig(
      id: row.id,
      name: row.name,
      baseUrl: row.baseUrl,
      mirrors: mirrors,
      type: type,
      authConfig: TrackerAuthConfig.fromJson(authJson),
      isEnabled: row.isEnabled,
      priority: row.priority,
      language: row.language,
      categories: categories,
      rateLimitMs: row.rateLimitMs,
      timeoutMs: row.timeoutMs,
      searchUrlTemplate: row.searchUrlTemplate,
      selectors: selectorsRaw.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Search History
  // ---------------------------------------------------------------------------

  Future<void> addSearchQuery(String query, {String? trackerId}) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return;
    await transaction(() async {
      await (delete(
        searchHistoryEntries,
      )..where((t) => t.query.equals(normalized))).go();
      await into(searchHistoryEntries).insert(
        SearchHistoryEntriesCompanion.insert(
          query: normalized,
          trackerId: Value<String?>(trackerId),
          searchedAt: Value<DateTime>(DateTime.now()),
        ),
      );
    });
  }

  Future<List<String>> getRecentSearchQueries({int limit = 20}) async {
    final rows =
        await (select(searchHistoryEntries)
              ..orderBy(<OrderingTerm Function(SearchHistoryEntries)>[
                (t) => OrderingTerm.desc(t.searchedAt),
                (t) => OrderingTerm.desc(t.id),
              ])
              ..limit(limit))
            .get();
    return rows.map((r) => r.query).toList(growable: false);
  }

  Future<int> clearSearchHistory() => delete(searchHistoryEntries).go();

  // ---------------------------------------------------------------------------
  // Watch Progress
  // ---------------------------------------------------------------------------

  Future<void> upsertWatchProgress(WatchProgress progress) async {
    await into(watchProgressEntries).insertOnConflictUpdate(
      WatchProgressEntriesCompanion.insert(
        mediaId: progress.mediaId,
        title: progress.title,
        posterUrl: Value<String?>(progress.posterUrl),
        torrentId: Value<String?>(progress.torrentId),
        fileIndex: Value<int>(progress.fileIndex),
        fileName: Value<String?>(progress.fileName),
        positionSeconds: Value<int>(progress.positionSeconds),
        durationSeconds: Value<int>(progress.durationSeconds),
        season: Value<int?>(progress.season),
        episode: Value<int?>(progress.episode),
        updatedAt: Value<DateTime>(progress.updatedAt),
      ),
    );
  }

  Future<List<WatchProgress>> getRecentWatchProgress({int limit = 30}) async {
    final rows =
        await (select(watchProgressEntries)
              ..orderBy(<OrderingTerm Function(WatchProgressEntries)>[
                (t) => OrderingTerm.desc(t.updatedAt),
              ])
              ..limit(limit))
            .get();
    return rows
        .map(
          (row) => WatchProgress(
            mediaId: row.mediaId,
            title: row.title,
            posterUrl: row.posterUrl,
            torrentId: row.torrentId,
            fileIndex: row.fileIndex,
            fileName: row.fileName,
            positionSeconds: row.positionSeconds,
            durationSeconds: row.durationSeconds,
            season: row.season,
            episode: row.episode,
            updatedAt: row.updatedAt,
          ),
        )
        .toList(growable: false);
  }

  // ---------------------------------------------------------------------------
  // Favorites
  // ---------------------------------------------------------------------------

  Future<void> addFavorite(MediaItem item) async {
    await into(favoriteEntries).insertOnConflictUpdate(
      FavoriteEntriesCompanion.insert(
        mediaId: item.id,
        mediaJson: jsonEncode(item.toJson()),
        addedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  Future<int> removeFavorite(String mediaId) {
    return (delete(
      favoriteEntries,
    )..where((t) => t.mediaId.equals(mediaId))).go();
  }

  Future<bool> isFavorite(String mediaId) async {
    final row = await (select(
      favoriteEntries,
    )..where((t) => t.mediaId.equals(mediaId))).getSingleOrNull();
    return row != null;
  }

  Future<List<MediaItem>> getFavorites() async {
    final rows =
        await (select(favoriteEntries)
              ..orderBy(<OrderingTerm Function(FavoriteEntries)>[
                (t) => OrderingTerm.desc(t.addedAt),
              ]))
            .get();
    return rows
        .map(
          (row) => MediaItem.fromJson(
            jsonDecode(row.mediaJson) as Map<String, dynamic>,
          ),
        )
        .toList(growable: false);
  }
}
