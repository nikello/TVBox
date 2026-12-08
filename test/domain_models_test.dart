import 'package:flutter_test/flutter_test.dart';
import 'package:tvbox_player/domain/models/app_settings.dart';
import 'package:tvbox_player/domain/models/media_item.dart';
import 'package:tvbox_player/domain/models/torrent_item.dart';
import 'package:tvbox_player/domain/models/tracker_config.dart';
import 'package:tvbox_player/domain/models/watch_progress.dart';

void main() {
  group('Domain models JSON round-trip', () {
    test('TrackerConfig round-trip preserves all fields', () {
      const config = TrackerConfig(
        id: 'jackett_main',
        name: 'Jackett',
        baseUrl: 'http://192.168.1.10:9117',
        mirrors: <String>['http://192.168.1.11:9117'],
        type: TrackerType.torznab,
        authConfig: TrackerAuthConfig(
          mode: TrackerAuthMode.apiKey,
          requiresCredentials: true,
        ),
        priority: 10,
        categories: <String>['movies', 'series'],
        searchUrlTemplate: '{baseUrl}/search?q={query}',
        selectors: <String, String>{'row': 'tr.item'},
      );

      final parsed = TrackerConfig.fromJson(config.toJson());
      expect(parsed, config);
      expect(parsed.candidateUrls, <String>[
        'http://192.168.1.10:9117',
        'http://192.168.1.11:9117',
      ]);
    });

    test('MediaItem round-trip preserves metadata', () {
      const item = MediaItem(
        id: 'tmdb_157336',
        title: 'Интерстеллар',
        originalTitle: 'Interstellar',
        year: 2014,
        posterUrl: 'https://example.com/poster.jpg',
        backdropUrl: 'https://example.com/backdrop.jpg',
        description: 'Sci-fi epic',
        genres: <String>['Sci-Fi', 'Drama'],
        rating: 8.7,
      );

      final parsed = MediaItem.fromJson(item.toJson());
      expect(parsed, item);
    });

    test('TorrentItem round-trip preserves release attributes', () {
      final item = TorrentItem(
        id: 'tor_1',
        trackerId: 'jackett_main',
        title: 'Interstellar.2014.2160p.UHD.BDRemux.HEVC.mkv',
        magnetOrUrl: 'magnet:?xt=urn:btih:123456',
        sizeBytes: 64424509440,
        seeders: 142,
        peers: 18,
        quality: '2160p',
        audioTracks: const <String>['RUS', 'ENG'],
        publishDate: DateTime.utc(2026, 1, 15),
      );

      final parsed = TorrentItem.fromJson(item.toJson());
      expect(parsed, item);
    });

    test('AppSettings round-trip preserves settings', () {
      const settings = AppSettings(
        activeTrackerIds: <String>['jackett_main'],
        languageCode: 'ru',
        downloadLimitKbps: 6400,
        uploadLimitKbps: 2048,
        maxConnections: 60,
        cacheLimitMb: 2048,
        cachePath: '/mnt/usb/cache',
        autoClearCache: false,
        engineMode: TorrentEngineMode.torrServer,
        torrServerUrl: 'http://192.168.1.50:8090',
        hwDecoding: false,
        defaultAudioLang: 'en',
        defaultSubLang: 'ru',
        uiMode: UiLayoutMode.tv,
      );

      final parsed = AppSettings.fromJson(settings.toJson());
      expect(parsed, settings);
    });

    test('WatchProgress computes clamped progressFraction', () {
      final progress = WatchProgress(
        mediaId: 'm1',
        title: 'Movie',
        positionSeconds: 900,
        durationSeconds: 3600,
        updatedAt: DateTime.utc(2026, 12, 7),
      );
      expect(progress.progressFraction, 0.25);
    });
  });
}
