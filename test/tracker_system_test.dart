import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tvbox_player/core/parsers/release_metadata_parser.dart';
import 'package:tvbox_player/data/local/app_database.dart';
import 'package:tvbox_player/data/local/secure_credentials_storage.dart';
import 'package:tvbox_player/data/tracker/configurable_tracker_provider.dart';
import 'package:tvbox_player/data/tracker/torznab_tracker_provider.dart';
import 'package:tvbox_player/data/tracker/tracker_repository.dart';
import 'package:tvbox_player/domain/models/tracker_config.dart';
import 'package:tvbox_player/domain/tracker/tracker_provider.dart';

void main() {
  group('ReleaseMetadataParser', () {
    test('extracts clean title, year, quality, codec, HDR, and audio', () {
      final parsed = ReleaseMetadataParser.parseTitle(
        'Interstellar.2014.UHD.BDRemux.2160p.HDR10.HEVC.Dub.RUS.ENG.mkv',
      );

      expect(parsed.cleanTitle, 'Interstellar');
      expect(parsed.year, 2014);
      expect(parsed.resolution, '2160p');
      expect(parsed.videoFormats, containsAll(<String>['HEVC', 'HDR']));
      expect(parsed.source, 'BDRemux');
      expect(parsed.audioTracks, containsAll(<String>['RUS', 'ENG']));
      expect(parsed.qualitySummary, '2160p HEVC HDR BDRemux');
    });

    test('parses series season/episode and human-readable byte sizes', () {
      final parsed = ReleaseMetadataParser.parseTitle(
        'Severance.S02E05.1080p.WEB-DL.x264.MVO',
      );
      expect(parsed.cleanTitle, 'Severance');
      expect(parsed.season, 2);
      expect(parsed.episode, 5);
      expect(parsed.resolution, '1080p');
      expect(parsed.source, 'WEB-DL');
      expect(parsed.audioTracks, contains('MVO'));

      expect(
        ReleaseMetadataParser.parseSizeBytes('14.5 GB'),
        (14.5 * 1024 * 1024 * 1024).round(),
      );
      expect(
        ReleaseMetadataParser.parseSizeBytes('1,5 ГБ'),
        (1.5 * 1024 * 1024 * 1024).round(),
      );
      expect(ReleaseMetadataParser.parseSizeBytes('700 MB'), 700 * 1024 * 1024);
      expect(ReleaseMetadataParser.formatBytes(1536 * 1024 * 1024), '1.50 GB');
    });
  });

  group('TorznabTrackerProvider', () {
    test('parses Torznab RSS XML and fails over to mirror', () async {
      final requestedHosts = <String>[];
      const sampleXml = '''
<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:torznab="http://torznab.com/schemas/2015/feed">
  <channel>
    <item>
      <title><![CDATA[Dune.Part.Two.2024.2160p.WEB-DL.HEVC.RUS]]></title>
      <guid>item-1</guid>
      <link>https://mirror.example/details/1</link>
      <pubDate>Mon, 07 Dec 2026 12:00:00 +0000</pubDate>
      <enclosure url="https://mirror.example/dl/1.torrent" length="16106127360" type="application/x-bittorrent" />
      <torznab:attr name="seeders" value="240" />
      <torznab:attr name="peers" value="275" />
      <torznab:attr name="size" value="16106127360" />
      <torznab:attr name="magneturl" value="magnet:?xt=urn:btih:0123456789abcdef0123456789abcdef01234567&amp;dn=Dune" />
    </item>
  </channel>
</rss>
''';

      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter((options) async {
          requestedHosts.add(options.uri.host);
          if (options.uri.host == 'primary.example') {
            throw DioException.connectionTimeout(
              requestOptions: options,
              timeout: const Duration(seconds: 1),
            );
          }
          if (options.uri.queryParameters['t'] == 'caps') {
            return ResponseBody.fromString('<caps></caps>', 200);
          }
          return ResponseBody.fromString(sampleXml, 200);
        });

      const config = TrackerConfig(
        id: 'torznab_1',
        name: 'Jackett',
        baseUrl: 'https://primary.example/api',
        mirrors: <String>['https://mirror.example/api'],
        type: TrackerType.torznab,
      );

      final provider = TorznabTrackerProvider(config: config, dio: dio);
      final status = await provider.healthCheck();
      expect(status.isOnline, isTrue);
      expect(status.activeBaseUrl, 'https://mirror.example/api');

      final res = await provider.search(const SearchQuery(query: 'Dune'));
      expect(res.items.length, 1);
      final item = res.items.first;
      expect(item.seeders, 240);
      expect(item.peers, 35);
      expect(item.sizeBytes, 16106127360);
      expect(item.quality, '2160p HEVC WEB-DL');
      expect(item.magnetOrUrl, startsWith('magnet:?xt=urn:btih:'));
      expect((await provider.resolveTorrent(item)).isTorrentFile, isFalse);
      final download = await provider.resolveTorrent(
        item.copyWith(magnetOrUrl: 'https://mirror.example/api?t=get&id=1'),
      );
      expect(download.isTorrentFile, isTrue);
      expect(
        requestedHosts,
        containsAll(<String>['primary.example', 'mirror.example']),
      );
    });
  });

  group('ConfigurableTrackerProvider', () {
    test('extracts releases from HTML table and JSON responses', () {
      const html = '''
<table>
  <tr class="torrent-row">
    <td class="title"><a href="/topic/42">The Matrix 1999 1080p BDRip RUS</a></td>
    <td class="size">8.5 GB</td>
    <td class="seeds">185</td>
    <td class="leech">12</td>
    <td><a class="magnet" href="magnet:?xt=urn:btih:abcdef0123456789abcdef0123456789abcdef01">Magnet</a></td>
  </tr>
</table>
''';

      final htmlItems = ConfigurableTrackerProvider.parseHtmlResults(
        html,
        trackerId: 'custom_html',
        baseUrl: 'https://tracker.example',
        selectors: const <String, String>{
          'row': 'tr.torrent-row',
          'title': 'td.title a',
          'detailsUrl': 'td.title a@href',
          'magnet': 'a.magnet@href',
          'sizeText': 'td.size',
          'seeders': 'td.seeds',
          'leechers': 'td.leech',
        },
      );

      expect(htmlItems.length, 1);
      expect(htmlItems.first.title, 'The Matrix 1999 1080p BDRip RUS');
      expect(htmlItems.first.seeders, 185);
      expect(htmlItems.first.peers, 12);
      expect(htmlItems.first.detailsUrl, 'https://tracker.example/topic/42');
      expect(htmlItems.first.quality, '1080p BDRip');

      final jsonItems = ConfigurableTrackerProvider.parseJsonResults(
        jsonEncode(<String, dynamic>{
          'results': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'j1',
              'title': 'Blade Runner 2049 2017 2160p HEVC',
              'magnet': 'magnet:?xt=urn:btih:1111111111111111111111111111111111111111',
              'size': '18.0 GB',
              'seeders': 99,
              'leechers': 7,
            },
          ],
        }),
        trackerId: 'custom_json',
        baseUrl: 'https://api.example',
      );

      expect(jsonItems.length, 1);
      expect(jsonItems.first.seeders, 99);
      expect(jsonItems.first.quality, '2160p HEVC');
    });
  });

  group('TrackerRepository', () {
    test('seeds defaults, runs multiSearch, groups releases, and imports/exports JSON', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter((options) async {
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{
              'results': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'r1',
                  'title': 'Inception 2010 1080p BDRip',
                  'magnet': 'magnet:?xt=urn:btih:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
                  'size': '10 GB',
                  'seeders': 50,
                },
                <String, dynamic>{
                  'id': 'r2',
                  'title': 'Inception 2010 2160p HDR HEVC',
                  'magnet': 'magnet:?xt=urn:btih:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
                  'size': '32 GB',
                  'seeders': 120,
                },
              ],
            }),
            200,
          );
        });

      final repo = TrackerRepository(
        database: db,
        dio: dio,
        credentialsStorage: SecureCredentialsStorage(),
      );

      final defaults = await repo.getTrackers();
      expect(defaults.length, 3);

      const custom = TrackerConfig(
        id: 'custom_1',
        name: 'Custom JSON',
        baseUrl: 'https://custom.example',
        type: TrackerType.customWeb,
        searchUrlTemplate: '{baseUrl}/api?q={query}',
        selectors: <String, String>{'format': 'json'},
      );

      final search = await repo.multiSearch(
        query: 'Inception',
        trackers: const <TrackerConfig>[custom],
      );

      expect(search.torrents.length, 2);
      expect(search.torrents.first.seeders, 120);
      expect(search.groups.length, 1);
      expect(search.groups.first.media.title, 'Inception');
      expect(search.groups.first.media.year, 2010);
      expect(search.groups.first.bestQuality, '2160p');

      final exported = repo.exportTrackersJson(const <TrackerConfig>[custom]);
      final importedCount = await repo.importTrackersJson(exported);
      expect(importedCount, 1);
    });
  });
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _handler(options);
}
