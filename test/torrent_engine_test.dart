import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tvbox_player/core/torrent/magnet_link.dart';
import 'package:tvbox_player/core/torrent/piece_priority_planner.dart';
import 'package:tvbox_player/core/torrent/ring_buffer_cache.dart';
import 'package:tvbox_player/data/torrent/embedded_torrent_engine.dart';
import 'package:tvbox_player/data/torrent/torr_server_engine.dart';
import 'package:tvbox_player/domain/torrent/torrent_engine.dart';

void main() {
  group('MagnetLink', () {
    test('parses 40-char hex magnet URI with trackers and web seeds', () {
      const raw =
          'magnet:?xt=urn:btih:ABCDEF0123456789ABCDEF0123456789ABCDEF01'
          '&dn=Interstellar+2014'
          '&xl=104857600'
          '&tr=udp%3A%2F%2Ftracker.example.org%3A6969'
          '&tr=https%3A%2F%2Ftracker2.example.org%2Fannounce'
          '&ws=https%3A%2F%2Fcdn.example.org%2Fmovie.mp4';

      final parsed = MagnetLink.parse(raw);

      expect(parsed.infoHash, 'abcdef0123456789abcdef0123456789abcdef01');
      expect(parsed.displayName, 'Interstellar 2014');
      expect(parsed.exactLength, 104857600);
      expect(parsed.trackers, <String>[
        'udp://tracker.example.org:6969',
        'https://tracker2.example.org/announce',
      ]);
      expect(parsed.webSeeds, <String>['https://cdn.example.org/movie.mp4']);
    });

    test('converts 32-char Base32 infohash to lowercase hex', () {
      // Base32 "MFRGGZDFMZTWQ2LKNNWG23TPOBYXE43U" = 20 bytes "abcdefg..."
      const base32 = 'MFRGGZDFMZTWQ2LKNNWG23TPOBYXE43U';
      final parsed = MagnetLink.parse('magnet:?xt=urn:btih:$base32');

      expect(parsed.infoHash.length, 40);
      expect(RegExp(r'^[0-9a-f]{40}$').hasMatch(parsed.infoHash), isTrue);
    });

    test('throws FormatException on invalid magnet URI', () {
      expect(
        () => MagnetLink.parse('https://example.com/file.torrent'),
        throwsFormatException,
      );
      expect(
        () => MagnetLink.parse('magnet:?dn=NoHash'),
        throwsFormatException,
      );
    });
  });

  group('PiecePriorityPlanner', () {
    test('marks header/footer critical and shifts high/normal on seek', () {
      // 100 MiB file, 1 MiB piece => 100 pieces (0..99).
      const fileSize = 100 * 1024 * 1024;
      const pieceSize = 1024 * 1024;

      final plan = PiecePriorityPlanner.plan(
        fileSizeBytes: fileSize,
        seekOffsetBytes: 50 * pieceSize,
        readaheadBytes: 10 * pieceSize,
      );

      expect(plan.totalPieces, 100);
      expect(plan.seekPieceIndex, 50);

      // Header (~2% = pieces 0, 1) and footer (~1% = piece 99) are critical.
      expect(plan.priorityFor(0), PiecePriority.critical);
      expect(plan.priorityFor(1), PiecePriority.critical);
      expect(plan.priorityFor(99), PiecePriority.critical);

      // Immediate seek window is high.
      expect(plan.priorityFor(50), PiecePriority.high);
      expect(plan.priorityFor(51), PiecePriority.high);
      expect(plan.priorityFor(52), PiecePriority.high);

      // Readahead window ahead of immediate pieces is normal.
      expect(plan.priorityFor(53), PiecePriority.normal);
      expect(plan.priorityFor(59), PiecePriority.normal);

      // Pieces outside header/footer/readahead remain none.
      expect(plan.priorityFor(25), PiecePriority.none);
      expect(plan.priorityFor(75), PiecePriority.none);
    });
  });

  group('RingBufferCache', () {
    test(
      'evicts least recently used chunks when capacity is exceeded',
      () async {
        final cache = RingBufferCache(maxBytes: 10);

        await cache.put('h:1', Uint8List.fromList(<int>[1, 2, 3, 4]));
        await cache.put('h:2', Uint8List.fromList(<int>[5, 6, 7, 8]));
        expect(cache.usedBytes, 8);

        // Touch 'h:1' so 'h:2' becomes least recently used.
        expect(await cache.get('h:1'), isNotNull);

        // Adding 4 bytes requires evicting 'h:2' (8 + 4 > 10).
        await cache.put('h:3', Uint8List.fromList(<int>[9, 10, 11, 12]));

        expect(cache.containsKey('h:1'), isTrue);
        expect(cache.containsKey('h:2'), isFalse);
        expect(cache.containsKey('h:3'), isTrue);
        expect(cache.usedBytes, 8);
        expect(cache.evictionsCount, 1);
      },
    );

    test(
      'persists and cleans up chunks on disk when directory is set',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'tvbox_cache_test_',
        );
        addTearDown(() async {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        final cache = RingBufferCache(maxBytes: 1024, cacheDirectory: tempDir);
        await cache.put('t1:0', Uint8List.fromList(<int>[10, 20, 30]));
        expect(await cache.get('t1:0'), <int>[10, 20, 30]);
        expect(tempDir.listSync(), isNotEmpty);

        await cache.clear();
        expect(cache.usedBytes, 0);
        expect(tempDir.listSync(), isEmpty);
      },
    );
  });

  group('EmbeddedTorrentEngine HTTP Range Server', () {
    test(
      'serves 200, 206 Partial Content, 416, and updates priority plan',
      () async {
        final payload = Uint8List.fromList(
          List<int>.generate(4096, (i) => i % 256),
        );
        final engine = EmbeddedTorrentEngine(
          pieceLengthBytes: 512,
          sourceResolver: (magnetOrUrl, fileIndex) async => (
            files: const <TorrentFileEntry>[
              TorrentFileEntry(index: 0, path: 'movie.mp4', sizeBytes: 4096),
            ],
            source: InMemoryByteSource(payload),
          ),
        );
        addTearDown(engine.dispose);

        final session = await engine.startStream(
          'magnet:?xt=urn:btih:0123456789abcdef0123456789abcdef01234567',
          title: 'Demo Movie',
        );
        expect(session.streamUrl.host, '127.0.0.1');
        expect(session.streamUrl.port, isPositive);

        final client = HttpClient();
        addTearDown(client.close);

        // Range request in the middle of the file.
        final req = await client.getUrl(session.streamUrl);
        req.headers.set(HttpHeaders.rangeHeader, 'bytes=1024-1535');
        final res = await req.close();
        expect(res.statusCode, HttpStatus.partialContent);
        expect(res.headers.value(HttpHeaders.acceptRangesHeader), 'bytes');
        expect(
          res.headers.value(HttpHeaders.contentRangeHeader),
          'bytes 1024-1535/4096',
        );
        final body = await res.fold<List<int>>(<int>[], (a, b) => a..addAll(b));
        expect(body, payload.sublist(1024, 1536));

        // Verify PiecePriorityPlanner shifted seek offset to piece 2 (1024 / 512).
        final plan = engine.lastPriorityPlanFor(session.infoHash);
        expect(plan, isNotNull);
        expect(plan!.seekPieceIndex, 2);
        expect(plan.priorityFor(2), PiecePriority.high);

        // Invalid range returns 416.
        final invalidReq = await client.getUrl(session.streamUrl);
        invalidReq.headers.set(HttpHeaders.rangeHeader, 'bytes=9000-9999');
        final invalidRes = await invalidReq.close();
        expect(invalidRes.statusCode, HttpStatus.requestedRangeNotSatisfiable);
        await invalidRes.drain<void>();

        await engine.stopStream(session.infoHash);
        expect(await engine.getCacheSizeBytes(), 0);
      },
    );
  });

  group('TorrServerEngine', () {
    test('waits for magnet metadata before selecting a video', () async {
      const hash = 'deadbeef0123456789abcdef0123456789abcdef';
      final actions = <String>[];
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter((options) async {
          final body = options.data as Map<String, dynamic>;
          final action = body['action'] as String;
          actions.add(action);
          if (action == 'get') expect(body['hash'], hash);
          return ResponseBody.fromString(
            jsonEncode({
              'hash': hash,
              if (action == 'get')
                'file_stats': [
                  {'id': 1, 'path': 'episode-01.mp4', 'length': 2048},
                  {'id': 2, 'path': 'episode-02.mp4', 'length': 4096},
                ],
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });
      addTearDown(dio.close);
      final engine = TorrServerEngine(
        baseUrl: 'http://localhost:8090',
        dio: dio,
      );

      final session = await engine.startStream(
        'magnet:?xt=urn:btih:$hash',
        fileIndex: 1,
      );
      expect(session.files.map((file) => file.index), [1, 2]);
      expect(session.streamUrl.queryParameters['index'], '1');
      await engine.stopStream(session.infoHash);
      expect(actions, ['add', 'get', 'drop']);
    });

    test('handles echo, startStream, getStats, and stopStream', () async {
      final requests = <({String method, String path, Object? data})>[];
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter((options) async {
          requests.add((
            method: options.method,
            path: options.uri.path,
            data: options.data,
          ));
          if (options.uri.path == '/echo') {
            return ResponseBody.fromString('MatriX.134', 200);
          }
          if (options.uri.path == '/torrents') {
            final body = options.data as Map<String, dynamic>;
            final action = body['action'];
            if (action == 'add') {
              return ResponseBody.fromString(
                jsonEncode(<String, dynamic>{
                  'hash': 'deadbeef0123456789abcdef0123456789abcdef',
                  'title': 'Sample Film',
                  'torrent_size': 2147483648,
                  'file_stats': <Map<String, dynamic>>[
                    <String, dynamic>{
                      'id': 1,
                      'path': 'Sample/readme.txt',
                      'length': 1024,
                    },
                    <String, dynamic>{
                      'id': 2,
                      'path': 'Sample/movie.mkv',
                      'length': 2147482624,
                    },
                  ],
                }),
                200,
                headers: <String, List<String>>{
                  Headers.contentTypeHeader: <String>[Headers.jsonContentType],
                },
              );
            }
            if (action == 'get') {
              return ResponseBody.fromString(
                jsonEncode(<String, dynamic>{
                  'download_speed': 5242880,
                  'upload_speed': 131072,
                  'active_peers': 14,
                  'total_peers': 32,
                  'preloaded_bytes': 16777216,
                  'torrent_size': 2147483648,
                  'bytes_read': 104857600,
                }),
                200,
                headers: <String, List<String>>{
                  Headers.contentTypeHeader: <String>[Headers.jsonContentType],
                },
              );
            }
            return ResponseBody.fromString('{}', 200);
          }
          return ResponseBody.fromString('{}', 200);
        });

      final engine = TorrServerEngine(
        baseUrl: 'http://192.168.1.50:8090/',
        dio: dio,
      );

      final health = await engine.healthCheck();
      expect(health.isReachable, isTrue);
      expect(health.version, 'MatriX.134');

      final session = await engine.startStream(
        'magnet:?xt=urn:btih:deadbeef0123456789abcdef0123456789abcdef',
      );
      expect(session.fileIndex, 2); // Auto-picked largest video file.
      expect(
        session.streamUrl.toString(),
        contains('http://192.168.1.50:8090/stream/movie.mkv'),
      );
      expect(session.streamUrl.queryParameters['index'], '2');

      final stats = await engine.getStats(session.infoHash);
      expect(stats, isNotNull);
      expect(stats!.downloadSpeedBytesPerSec, 5242880);
      expect(stats.activePeers, 14);

      await engine.stopStream(session.infoHash);
      expect(
        requests.any(
          (r) =>
              r.path == '/torrents' &&
              (r.data as Map<String, dynamic>)['action'] == 'drop',
        ),
        isTrue,
      );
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
