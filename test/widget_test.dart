import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tvbox_player/data/local/app_database.dart';
import 'package:tvbox_player/data/local/app_settings_repository.dart';
import 'package:tvbox_player/data/torrent/torrent_engine_provider.dart';
import 'package:tvbox_player/data/tracker/tracker_repository.dart';
import 'package:tvbox_player/domain/models/app_settings.dart';
import 'package:tvbox_player/domain/models/media_item.dart';
import 'package:tvbox_player/domain/models/torrent_item.dart';
import 'package:tvbox_player/domain/models/tracker_config.dart';
import 'package:tvbox_player/domain/tracker/tracker_provider.dart';
import 'package:tvbox_player/features/details/presentation/media_details_screen.dart';
import 'package:tvbox_player/features/details/presentation/media_group_card.dart';
import 'package:tvbox_player/features/player/presentation/player_screen.dart';
import 'package:tvbox_player/l10n/app_localizations.dart';
import 'package:tvbox_player/main.dart';

void main() {
  testWidgets('release picker plays the selected file and drops the stream', (
    tester,
  ) async {
    const hash = 'deadbeef0123456789abcdef0123456789abcdef';
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(
      () => db.saveSettings(
        const AppSettings(engineMode: TorrentEngineMode.torrServer),
      ),
    );
    final actions = <String>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final body = options.data as Map<String, dynamic>;
            actions.add(body['action'] as String);
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                data: {
                  'hash': hash,
                  'file_stats': [
                    {'id': 1, 'path': 'episode-01.mp4', 'length': 2048},
                    {'id': 2, 'path': 'episode-02.mp4', 'length': 4096},
                    {'id': 3, 'path': 'readme.txt', 'length': 24},
                  ],
                },
              ),
            );
          },
        ),
      );
    addTearDown(() async {
      dio.close();
      await db.close();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          dioProvider.overrideWithValue(dio),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaDetailsScreen(
            group: MediaGroup(
              media: MediaItem(id: 'show', title: 'Sample Series'),
              torrents: [
                TorrentItem(
                  id: 'release',
                  trackerId: 'test',
                  title: 'Sample Release',
                  magnetOrUrl: 'magnet:?xt=urn:btih:$hash',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Sample Release'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a video file'), findsOneWidget);
    expect(find.text('readme.txt'), findsNothing);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(actions, ['add', 'drop']);

    await tester.tap(find.text('Sample Release'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('episode-01.mp4'));
    await tester.pumpAndSettle();
    final player = tester.widget<PlayerScreen>(find.byType(PlayerScreen));
    expect(player.streamUrl.queryParameters['index'], '1');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(actions, ['add', 'drop', 'add', 'add', 'drop']);
  });

  ProviderContainer createTestContainer(AppDatabase db) {
    final dio = Dio();
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.uri.host == 'tvbox.example' &&
              options.uri.path == '/echo') {
            handler.resolve(
              Response<String>(
                requestOptions: options,
                statusCode: 200,
                data: 'MatriX.test',
              ),
            );
            return;
          }
          final query = options.queryParameters['q'].toString();
          final title = options.uri.host == 'archive.org'
              ? (query.contains('Example Film')
                    ? 'Example Film'
                    : 'Archive Film')
              : 'Mirror Film 2024 1080p';
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: options.uri.host == 'archive.org'
                  ? <String, dynamic>{
                      'response': <String, dynamic>{
                        'docs': <Map<String, dynamic>>[
                          {'identifier': 'film', 'title': title, 'year': 2024},
                        ],
                      },
                    }
                  : '{"results":[{"title":"$title","magnet":"magnet:?xt=urn:btih:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"}]}',
            ),
          );
        },
      ),
    );
    return ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        dioProvider.overrideWithValue(dio),
      ],
    );
  }

  testWidgets('saves the TorrServer address and checks that endpoint', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final container = createTestContainer(db);
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TvBoxApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Network & Torrent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('External TorrServer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TorrServer URL'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      'HTTP://TVBOX.EXAMPLE:8090',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(
      (await db.loadSettings()).torrServerUrl,
      'http://tvbox.example:8090',
    );

    await tester.tap(find.text('Test TorrServer connection'));
    await tester.pumpAndSettle();
    expect(find.text('TorrServer is reachable.\nMatriX.test'), findsOneWidget);
  });

  testWidgets('D-pad moves between TV content and the navigation rail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final container = createTestContainer(db);
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TvBoxApp()),
    );
    await tester.pumpAndSettle();
    final rail = find.byType(NavigationRail);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationRail>(rail).extended, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationRail>(rail).extended, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationRail>(rail).selectedIndex, 1);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('TV layout uses NavigationRail and switches language live', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    final container = createTestContainer(db);
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TvBoxApp()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Catalog'), findsWidgets);

    // Navigate to Settings via NavigationRail.
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Interface & Language'), findsWidgets);

    // Switch language on the fly to Russian.
    await tester.tap(find.text('Русский'));
    await tester.pumpAndSettle();

    expect(find.text('Настройки'), findsWidgets);
    expect(find.text('Интерфейс и язык'), findsWidgets);

    final persisted = await db.loadSettings();
    expect(persisted.languageCode, 'ru');
  });

  testWidgets('Mobile layout uses bottom NavigationBar', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    final container = createTestContainer(db);
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TvBoxApp()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });
  testWidgets(
    'catalog persists tracker selection and search can include all trackers',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final db = AppDatabase(NativeDatabase.memory());
      final container = createTestContainer(db);
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TvBoxApp(),
        ),
      );
      await tester.pumpAndSettle();
      await db.upsertTracker(
        const TrackerConfig(
          id: 'mirror',
          name: 'Test indexer',
          baseUrl: 'https://indexer.example',
          type: TrackerType.customWeb,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Archive Film'), findsWidgets);
      await tester.tap(find.text('Active tracker: Archive.org Open Cinema'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Test indexer'));
      await tester.pumpAndSettle();
      expect((await db.loadSettings()).activeTrackerIds, ['mirror']);
      expect(find.text('Mirror Film'), findsWidgets);

      await tester.tap(find.byIcon(Icons.search_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Example Film');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Mirror Film'), findsOneWidget);
      expect(find.widgetWithText(MediaGroupCard, 'Example Film'), findsNothing);
      expect(await db.getRecentSearchQueries(), ['Example Film']);

      await tester.tap(find.text('All enabled trackers'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ActionChip, 'Example Film'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(MediaGroupCard, 'Example Film'),
        findsOneWidget,
      );
      expect(find.text('Mirror Film'), findsOneWidget);
      await tester.tap(find.text('Mirror Film'));
      await tester.pumpAndSettle();
      expect(find.text('Releases'), findsOneWidget);
      expect(find.text('Mirror Film 2024 1080p'), findsOneWidget);
    },
  );
  testWidgets('adds a Torznab tracker without storing its key in Drift', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final container = createTestContainer(db);
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TvBoxApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trackers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Torznab tracker'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'My Torznab');
    await tester.enterText(fields.at(1), 'invalid');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter an HTTP or HTTPS URL'), findsOneWidget);

    await tester.enterText(fields.at(1), 'https://indexer.example/api');
    await tester.enterText(fields.at(2), 'https://mirror.example/api');
    await tester.enterText(fields.at(3), 'test-key');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);

    final tracker = (await db.getAllTrackers()).singleWhere(
      (item) => item.name == 'My Torznab',
    );
    expect(tracker.type, TrackerType.torznab);
    expect(tracker.mirrors, ['https://mirror.example/api']);
    expect(tracker.toJson().toString(), isNot(contains('test-key')));
    final repository = container.read(trackerRepositoryProvider);
    expect((await repository.loadCredentials(tracker.id))?.apiKey, 'test-key');
  });
}
