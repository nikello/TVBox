import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:tvbox_player/core/torrent/magnet_link.dart';
import 'package:tvbox_player/core/torrent/piece_priority_planner.dart';
import 'package:tvbox_player/core/torrent/ring_buffer_cache.dart';
import 'package:tvbox_player/data/torrent/native_torrent_backend.dart';
import 'package:tvbox_player/domain/torrent/torrent_engine.dart';

/// Byte-level source backing a file served by [EmbeddedTorrentEngine].
abstract class EmbeddedByteSource {
  Future<int> get sizeBytes;
  Future<Uint8List> readRange(int start, int endInclusive);
  Future<void> close() async {}
}

/// In-memory [EmbeddedByteSource] used for deterministic testing and previews.
class InMemoryByteSource extends EmbeddedByteSource {
  InMemoryByteSource(this._bytes);

  final Uint8List _bytes;

  @override
  Future<int> get sizeBytes async => _bytes.length;

  @override
  Future<Uint8List> readRange(int start, int endInclusive) async {
    return Uint8List.sublistView(_bytes, start, endInclusive + 1);
  }
}

/// Local file [EmbeddedByteSource] backed by random file access.
class LocalFileByteSource extends EmbeddedByteSource {
  LocalFileByteSource(this._file);

  final File _file;
  int? _cachedLength;

  @override
  Future<int> get sizeBytes async {
    return _cachedLength ??= await _file.length();
  }

  @override
  Future<Uint8List> readRange(int start, int endInclusive) async {
    final handle = await _file.open();
    try {
      await handle.setPosition(start);
      final length = endInclusive - start + 1;
      return await handle.read(length);
    } finally {
      await handle.close();
    }
  }
}

/// HTTP Range / Web-Seed [EmbeddedByteSource] using [Dio].
class HttpByteSource extends EmbeddedByteSource {
  HttpByteSource(this.uri, {Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 20),
              followRedirects: true,
            ),
          );

  final Uri uri;
  final Dio _dio;
  int? _cachedSize;

  @override
  Future<int> get sizeBytes async {
    if (_cachedSize != null) return _cachedSize!;
    try {
      final response = await _dio.headUri<void>(uri);
      final header = response.headers.value(HttpHeaders.contentLengthHeader);
      final parsed = header != null ? int.tryParse(header) : null;
      if (parsed != null && parsed > 0) {
        _cachedSize = parsed;
        return parsed;
      }
    } on DioException {
      // Fallback to a 1-byte range request to discover Content-Range total.
    }

    final probe = await _dio.getUri<List<int>>(
      uri,
      options: Options(
        responseType: ResponseType.bytes,
        headers: const <String, String>{'Range': 'bytes=0-0'},
      ),
    );
    final contentRange = probe.headers.value(HttpHeaders.contentRangeHeader);
    if (contentRange != null) {
      final slashIndex = contentRange.lastIndexOf('/');
      if (slashIndex >= 0) {
        final total = int.tryParse(contentRange.substring(slashIndex + 1));
        if (total != null && total > 0) {
          _cachedSize = total;
          return total;
        }
      }
    }
    final lengthHeader = probe.headers.value(HttpHeaders.contentLengthHeader);
    final fallbackLength = lengthHeader != null
        ? int.tryParse(lengthHeader)
        : null;
    if (fallbackLength != null && fallbackLength > 0) {
      _cachedSize = fallbackLength;
      return fallbackLength;
    }
    throw TorrentEngineException('Could not determine content length for $uri');
  }

  @override
  Future<Uint8List> readRange(int start, int endInclusive) async {
    final response = await _dio.getUri<List<int>>(
      uri,
      options: Options(
        responseType: ResponseType.bytes,
        headers: <String, String>{'Range': 'bytes=$start-$endInclusive'},
      ),
    );
    final data = response.data ?? const <int>[];
    final bytes = Uint8List.fromList(data);
    final expectedLen = endInclusive - start + 1;
    if (response.statusCode == HttpStatus.ok && bytes.length > expectedLen) {
      return Uint8List.sublistView(bytes, start, endInclusive + 1);
    }
    return bytes;
  }
}

/// Callback resolving a magnet/URL into a streamable [EmbeddedByteSource] and
/// file list. Allows plugging in custom or native FFI torrent backends.
typedef EmbeddedSourceResolver =
    Future<({List<TorrentFileEntry> files, EmbeddedByteSource source})>
    Function(String magnetOrUrl, int fileIndex);

/// Built-in streaming [TorrentEngine] running a local HTTP server with
/// `Accept-Ranges: bytes` / `206 Partial Content`, piece priority planning,
/// and bounded LRU ring-buffer caching.
class EmbeddedTorrentEngine implements TorrentEngine {
  EmbeddedTorrentEngine({
    TorrentLimits initialLimits = const TorrentLimits(),
    Dio? dio,
    EmbeddedSourceResolver? sourceResolver,
    int pieceLengthBytes = 512 * 1024,
  }) : _limits = initialLimits,
       _dio = dio ?? Dio(),
       _native = NativeTorrentBackend(initialLimits),
       _cache = RingBufferCache(
         maxBytes: initialLimits.cacheLimitMb * 1024 * 1024,
         cacheDirectory: initialLimits.cachePath.isNotEmpty
             ? Directory(initialLimits.cachePath)
             : null,
       ) {
    _sourceResolver = sourceResolver;
    _pieceLengthBytes = pieceLengthBytes;
  }

  TorrentLimits _limits;
  final Dio _dio;
  final NativeTorrentBackend _native;
  late final EmbeddedSourceResolver? _sourceResolver;
  late final int _pieceLengthBytes;
  final RingBufferCache _cache;

  HttpServer? _server;
  final Map<String, _EmbeddedSession> _sessions = <String, _EmbeddedSession>{};

  int? get localPort => _server?.port;
  TorrentLimits get limits => _limits;

  /// Exposes the most recent [PiecePriorityPlan] computed for [infoHash]
  /// (useful for diagnostics and tests).
  PiecePriorityPlan? lastPriorityPlanFor(String infoHash) =>
      _sessions[infoHash]?.lastPlan;

  Future<void> ensureStarted() async {
    if (_server != null) return;
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server!.listen(_handleHttpRequest);
  }

  @override
  Future<EngineHealth> healthCheck() async {
    final sw = Stopwatch()..start();
    try {
      await ensureStarted();
      sw.stop();
      return EngineHealth(
        isReachable: true,
        engineName: 'Embedded HTTP Range Engine',
        latencyMs: sw.elapsedMilliseconds,
        version: 'port:${_server?.port}',
      );
    } catch (error) {
      sw.stop();
      return EngineHealth(
        isReachable: false,
        engineName: 'Embedded HTTP Range Engine',
        latencyMs: sw.elapsedMilliseconds,
        errorMessage: error.toString(),
      );
    }
  }

  @override
  Future<List<TorrentFileEntry>> listFiles(String magnetOrUrl) async {
    if (_usesNativeSource(magnetOrUrl)) return _native.listFiles(magnetOrUrl);
    final resolved = await _resolveSource(magnetOrUrl, 0);
    await resolved.source.close();
    return resolved.files;
  }

  @override
  Future<TorrentStreamSession> startStream(
    String magnetOrUrl, {
    int fileIndex = 0,
    bool isTorrentFile = false,
    String? title,
    String? posterUrl,
  }) async {
    if (_sourceResolver == null &&
        (isTorrentFile || NativeTorrentBackend.supportsSource(magnetOrUrl))) {
      return _native.startStream(
        magnetOrUrl,
        fileIndex: fileIndex,
        title: title,
      );
    }
    await ensureStarted();

    final infoHash = MagnetLink.resolveId(magnetOrUrl);
    final existing = _sessions.remove(infoHash);
    await existing?.source.close();

    final resolved = await _resolveSource(magnetOrUrl, fileIndex);
    final totalSize = await resolved.source.sizeBytes;
    final selectedFile = resolved.files.isNotEmpty
        ? resolved.files.firstWhere(
            (f) => f.index == fileIndex,
            orElse: () => resolved.files.first,
          )
        : TorrentFileEntry(
            index: fileIndex,
            path: title ?? 'stream.mp4',
            sizeBytes: totalSize,
          );

    final sessionTitle = title?.trim().isNotEmpty == true
        ? title!.trim()
        : selectedFile.fileName;

    final plan = PiecePriorityPlanner.plan(
      fileSizeBytes: totalSize,
      pieceLengthBytes: _pieceLengthBytes,
    );

    _sessions[infoHash] = _EmbeddedSession(
      infoHash: infoHash,
      title: sessionTitle,
      fileIndex: selectedFile.index,
      files: resolved.files,
      totalSizeBytes: totalSize,
      source: resolved.source,
      lastPlan: plan,
    );

    final streamUrl = Uri(
      scheme: 'http',
      host: '127.0.0.1',
      port: _server!.port,
      pathSegments: <String>['stream', infoHash, '${selectedFile.index}'],
    );

    return TorrentStreamSession(
      infoHash: infoHash,
      title: sessionTitle,
      streamUrl: streamUrl,
      fileIndex: selectedFile.index,
      files: resolved.files,
      totalSizeBytes: totalSize,
    );
  }

  @override
  Future<void> stopStream(String infoHash) async {
    await _native.stopStream(infoHash);
    final session = _sessions.remove(infoHash);
    await session?.source.close();
    if (_limits.autoClearCache) {
      await _cache.removeByPrefix(infoHash);
    }
  }

  @override
  Future<TorrentStats?> getStats(String infoHash) async {
    if (_native.hasSession(infoHash)) return _native.getStats(infoHash);
    final session = _sessions[infoHash];
    if (session == null) return null;
    return TorrentStats(
      infoHash: infoHash,
      downloadSpeedBytesPerSec: session.lastDownloadSpeedBps,
      activePeers: session.activeRequests,
      totalPeers: _limits.maxConnections,
      preloadedBytes: _cache.usedBytes,
      totalSizeBytes: session.totalSizeBytes,
      downloadedBytes: session.bytesServed,
      cacheUsedBytes: _cache.usedBytes,
      statusMessage: 'HTTP Range Server (:${_server?.port ?? 0})',
    );
  }

  @override
  Future<void> updateLimits(TorrentLimits limits) async {
    _limits = limits;
    _cache.updateCacheDirectory(
      limits.cachePath.isNotEmpty ? Directory(limits.cachePath) : null,
    );
    await Future.wait([
      _cache.updateMaxBytes(limits.cacheLimitMb * 1024 * 1024),
      _native.updateLimits(limits),
    ]);
  }

  @override
  Future<int> getCacheSizeBytes() async => _cache.usedBytes;

  @override
  Future<void> clearCache() async {
    await _cache.clear();
  }

  @override
  Future<void> dispose() async {
    await _native.dispose();
    for (final session in _sessions.values) {
      await session.source.close();
    }
    _sessions.clear();
    await _cache.clear();
    await _server?.close(force: true);
    _server = null;
  }

  bool _usesNativeSource(String source) =>
      _sourceResolver == null && NativeTorrentBackend.supportsSource(source);

  Future<({List<TorrentFileEntry> files, EmbeddedByteSource source})>
  _resolveSource(String magnetOrUrl, int fileIndex) async {
    if (_sourceResolver != null) {
      return _sourceResolver(magnetOrUrl, fileIndex);
    }

    if (MagnetLink.isMagnetUri(magnetOrUrl)) {
      final magnet = MagnetLink.parse(magnetOrUrl);
      if (magnet.webSeeds.isNotEmpty) {
        final wsUri = Uri.parse(magnet.webSeeds.first);
        final source = HttpByteSource(wsUri, dio: _dio);
        final size = magnet.exactLength ?? await source.sizeBytes;
        return (
          files: <TorrentFileEntry>[
            TorrentFileEntry(
              index: 0,
              path:
                  wsUri.pathSegments.lastOrNull ??
                  magnet.displayName ??
                  'video.mp4',
              sizeBytes: size,
            ),
          ],
          source: source,
        );
      }
      throw const TorrentEngineException('No usable web seed in magnet URI.');
    }

    final parsed = Uri.tryParse(magnetOrUrl);
    if (parsed != null &&
        (parsed.isScheme('http') || parsed.isScheme('https'))) {
      final source = HttpByteSource(parsed, dio: _dio);
      final size = await source.sizeBytes;
      final fileName = parsed.pathSegments.isNotEmpty
          ? parsed.pathSegments.last
          : 'stream.mp4';
      return (
        files: <TorrentFileEntry>[
          TorrentFileEntry(index: 0, path: fileName, sizeBytes: size),
        ],
        source: source,
      );
    }

    final localFile = File(magnetOrUrl);
    if (await localFile.exists()) {
      final source = LocalFileByteSource(localFile);
      final size = await source.sizeBytes;
      return (
        files: <TorrentFileEntry>[
          TorrentFileEntry(index: 0, path: localFile.path, sizeBytes: size),
        ],
        source: source,
      );
    }

    throw TorrentEngineException('Unsupported stream source: $magnetOrUrl');
  }

  Future<void> _handleHttpRequest(HttpRequest request) async {
    final segments = request.uri.pathSegments;
    if (segments.length < 2 || segments[0] != 'stream') {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
      return;
    }

    final infoHash = segments[1];
    final session = _sessions[infoHash];
    if (session == null ||
        segments.elementAtOrNull(2) != '${session.fileIndex}') {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
      return;
    }

    final totalSize = session.totalSizeBytes;
    final response = request.response;
    response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
    final activeFile = session.files
        .where((file) => file.index == session.fileIndex)
        .firstOrNull;
    response.headers.contentType = _contentTypeFor(
      activeFile?.path ?? session.title,
    );

    if (totalSize <= 0) {
      response.statusCode = HttpStatus.noContent;
      await response.close();
      return;
    }

    final rangeHeader = request.headers.value(HttpHeaders.rangeHeader);
    final parsedRange = _parseRangeHeader(rangeHeader, totalSize);
    if (rangeHeader != null && parsedRange == null) {
      response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
      response.headers.set(
        HttpHeaders.contentRangeHeader,
        'bytes */$totalSize',
      );
      await response.close();
      return;
    }

    final start = parsedRange?.start ?? 0;
    final end = parsedRange?.end ?? (totalSize - 1);
    final contentLength = end - start + 1;

    session.lastPlan = PiecePriorityPlanner.plan(
      fileSizeBytes: totalSize,
      pieceLengthBytes: _pieceLengthBytes,
      seekOffsetBytes: start,
    );

    if (parsedRange != null) {
      response.statusCode = HttpStatus.partialContent;
      response.headers.set(
        HttpHeaders.contentRangeHeader,
        'bytes $start-$end/$totalSize',
      );
    } else {
      response.statusCode = HttpStatus.ok;
    }
    response.headers.set(HttpHeaders.contentLengthHeader, '$contentLength');

    if (request.method == 'HEAD') {
      await response.close();
      return;
    }

    session.activeRequests++;
    final sw = Stopwatch()..start();
    try {
      const chunkSize = 256 * 1024;
      var cursor = start;
      while (cursor <= end && identical(_sessions[infoHash], session)) {
        final chunkEnd = math.min(cursor + chunkSize - 1, end);
        final bytes = await _readWithCache(session, cursor, chunkEnd);
        response.add(bytes);
        await response.flush();
        session.bytesServed += bytes.length;
        await _throttleIfNeeded(bytes.length, sw.elapsedMilliseconds);
        cursor = chunkEnd + 1;
      }
      sw.stop();
      if (sw.elapsedMilliseconds > 0) {
        session.lastDownloadSpeedBps =
            ((contentLength * 1000) / sw.elapsedMilliseconds).round();
      }
    } catch (_) {
      // Client disconnected mid-stream (normal during Seek in media_kit).
    } finally {
      session.activeRequests = math.max(0, session.activeRequests - 1);
      try {
        await response.close();
      } catch (_) {
        // Ignore already-closed sink.
      }
    }
  }

  Future<Uint8List> _readWithCache(
    _EmbeddedSession session,
    int start,
    int endInclusive,
  ) async {
    final cacheKey =
        '${session.infoHash}:${session.fileIndex}:$start-$endInclusive';
    final cached = await _cache.get(cacheKey);
    if (cached != null) return cached;

    final fetched = await session.source.readRange(start, endInclusive);
    if (identical(_sessions[session.infoHash], session)) {
      await _cache.put(cacheKey, fetched);
    }
    return fetched;
  }

  Future<void> _throttleIfNeeded(int bytesTransferred, int elapsedMs) async {
    final limitKbps = _limits.downloadLimitKbps;
    if (limitKbps <= 0 || bytesTransferred <= 0) return;
    final bytesPerSec = limitKbps * 1024;
    final minDurationMs = (bytesTransferred * 1000) ~/ bytesPerSec;
    if (minDurationMs > elapsedMs && minDurationMs > 5) {
      await Future<void>.delayed(
        Duration(milliseconds: math.min(minDurationMs - elapsedMs, 250)),
      );
    }
  }

  ContentType _contentTypeFor(String title) {
    final lower = title.toLowerCase();
    if (lower.endsWith('.mp4') || lower.endsWith('.m4v')) {
      return ContentType('video', 'mp4');
    }
    if (lower.endsWith('.webm')) {
      return ContentType('video', 'webm');
    }
    if (lower.endsWith('.mkv')) {
      return ContentType('video', 'x-matroska');
    }
    return ContentType.binary;
  }

  ({int start, int end})? _parseRangeHeader(String? header, int totalSize) {
    if (header == null || header.isEmpty) return null;
    final match = RegExp(r'^bytes=(\d*)-(\d*)$').firstMatch(header.trim());
    if (match == null) return null;

    final startStr = match.group(1)!;
    final endStr = match.group(2)!;
    if (startStr.isEmpty && endStr.isEmpty) return null;

    int start;
    int end;
    if (startStr.isEmpty) {
      final suffix = int.parse(endStr);
      if (suffix <= 0) return null;
      start = math.max(0, totalSize - suffix);
      end = totalSize - 1;
    } else {
      start = int.parse(startStr);
      end = endStr.isEmpty ? totalSize - 1 : int.parse(endStr);
    }

    if (start < 0 || start >= totalSize || end < start) {
      return null;
    }
    end = math.min(end, totalSize - 1);
    return (start: start, end: end);
  }
}

class _EmbeddedSession {
  _EmbeddedSession({
    required this.infoHash,
    required this.title,
    required this.fileIndex,
    required this.files,
    required this.totalSizeBytes,
    required this.source,
    required this.lastPlan,
  });

  final String infoHash;
  final String title;
  final int fileIndex;
  final List<TorrentFileEntry> files;
  final int totalSizeBytes;
  final EmbeddedByteSource source;
  PiecePriorityPlan lastPlan;
  int bytesServed = 0;
  int activeRequests = 0;
  int lastDownloadSpeedBps = 0;
}
