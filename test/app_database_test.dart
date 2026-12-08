import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tvbox_player/data/local/app_database.dart';
import 'package:tvbox_player/domain/models/app_settings.dart';
import 'package:tvbox_player/domain/models/media_item.dart';
import 'package:tvbox_player/domain/models/tracker_config.dart';
import 'package:tvbox_player/domain/models/watch_progress.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('saves and loads AppSettings', () async {
    expect(await db.loadSettings(), const AppSettings());

    const updated = AppSettings(
      languageCode: 'ru',
      downloadLimitKbps: 3840,
      uiMode: UiLayoutMode.tv,
    );
    await db.saveSettings(updated);

    expect(await db.loadSettings(), updated);
  });

  test('stores, orders, and deletes TrackerConfigs', () async {
    const lowPriority = TrackerConfig(
      id: 't_low',
      name: 'Alpha',
      baseUrl: 'https://alpha.example',
      priority: 1,
    );
    const highPriority = TrackerConfig(
      id: 't_high',
      name: 'Beta',
      baseUrl: 'https://beta.example',
      type: TrackerType.torznab,
      priority: 10,
    );

    await db.upsertTracker(lowPriority);
    await db.upsertTracker(highPriority);

    final trackers = await db.getAllTrackers();
    expect(trackers.map((t) => t.id).toList(), <String>['t_high', 't_low']);

    await db.deleteTracker('t_low');
    final afterDelete = await db.getAllTrackers();
    expect(afterDelete.single.id, 't_high');
  });

  test('deduplicates search history and clears it', () async {
    await db.addSearchQuery('Interstellar');
    await db.addSearchQuery('Dune');
    await db.addSearchQuery('Interstellar');

    final queries = await db.getRecentSearchQueries();
    expect(queries, <String>['Interstellar', 'Dune']);

    await db.clearSearchHistory();
    expect(await db.getRecentSearchQueries(), isEmpty);
  });

  test('upserts watch progress and manages favorites', () async {
    final progress = WatchProgress(
      mediaId: 'movie_1',
      title: 'Interstellar',
      positionSeconds: 120,
      durationSeconds: 7200,
      updatedAt: DateTime.utc(2026, 12, 7, 10),
    );
    await db.upsertWatchProgress(progress);

    final list = await db.getRecentWatchProgress();
    expect(list.length, 1);
    expect(list.first.positionSeconds, 120);

    const media = MediaItem(id: 'movie_1', title: 'Interstellar', year: 2014);
    await db.addFavorite(media);
    expect(await db.isFavorite('movie_1'), isTrue);
    expect((await db.getFavorites()).single, media);

    await db.removeFavorite('movie_1');
    expect(await db.isFavorite('movie_1'), isFalse);
  });
}
