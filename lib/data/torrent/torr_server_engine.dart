import 'package:dio/dio.dart';
import 'package:tvbox_player/core/torrent/magnet_link.dart';
import 'package:tvbox_player/domain/torrent/torrent_engine.dart';

/// [TorrentEngine] implementation communicating with an external TorrServer
/// instance over its HTTP/JSON API.
class TorrServerEngine implements TorrentEngine {
  TorrServerEngine({
    required String baseUrl,
    Dio? dio,
    TorrentLimits initialLimits = const TorrentLimits(),
  }) : _baseUrl = _normalizeBaseUrl(baseUrl),
       _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 8),
               receiveTimeout: const Duration(seconds: 15),
             ),
           ),
       _limits = initialLimits;

  String _baseUrl;
  final Dio _dio;
  TorrentLimits _limits;
  final Set<String> _activeHashes = <String>{};

  String get baseUrl => _baseUrl;

  void updateBaseUrl(String baseUrl) {
    _baseUrl = _normalizeBaseUrl(baseUrl);
  }

  static String _normalizeBaseUrl(String raw) {
    var trimmed = raw.trim();
    if (trimmed.isEmpty) return 'http://127.0.0.1:8090';
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'http://$trimmed';
    }
    return trimmed;
  }

  @override
  Future<EngineHealth> healthCheck() async {
    final sw = Stopwatch()..start();
    try {
      final response = await _dio.get<dynamic>('$_baseUrl/echo');
      sw.stop();
      final version = response.data?.toString().trim();
      return EngineHealth(
        isReachable: response.statusCode != null && response.statusCode! < 400,
        engineName: 'TorrServer',
        latencyMs: sw.elapsedMilliseconds,
        version: (version != null && version.isNotEmpty) ? version : null,
      );
    } on DioException catch (error) {
      sw.stop();
      return EngineHealth(
        isReachable: false,
        engineName: 'TorrServer',
        latencyMs: sw.elapsedMilliseconds,
        errorMessage: error.message ?? 'Connection failed',
      );
    } catch (error) {
      sw.stop();
      return EngineHealth(
        isReachable: false,
        engineName: 'TorrServer',
        latencyMs: sw.elapsedMilliseconds,
        errorMessage: error.toString(),
      );
    }
  }

  @override
  Future<List<TorrentFileEntry>> listFiles(String magnetOrUrl) async {
    final torrent = await _loadTorrent(magnetOrUrl);
    return torrent.files;
  }

  @override
  Future<TorrentStreamSession> startStream(
    String magnetOrUrl, {
    int fileIndex = 0,
    bool isTorrentFile = false,
    String? title,
    String? posterUrl,
  }) async {
    final (:hash, :payload, :files) = await _loadTorrent(
      magnetOrUrl,
      title: title,
      posterUrl: posterUrl,
    );

    _activeHashes.add(hash);

    final selectedFile = _pickFile(files, fileIndex);
    final selectedIndex =
        selectedFile?.index ?? (fileIndex > 0 ? fileIndex : 1);
    final fileName = selectedFile?.fileName ?? 'video.mkv';
    final totalSize =
        selectedFile?.sizeBytes ??
        (payload['torrent_size'] as num?)?.toInt() ??
        0;

    final streamUrl =
        Uri.parse('$_baseUrl/stream/${Uri.encodeComponent(fileName)}').replace(
          queryParameters: <String, String>{
            'link': hash,
            'index': '$selectedIndex',
            'play': '',
          },
        );

    return TorrentStreamSession(
      infoHash: hash,
      title: (payload['title'] as String?)?.trim().isNotEmpty == true
          ? (payload['title'] as String).trim()
          : (title ?? fileName),
      streamUrl: streamUrl,
      fileIndex: selectedIndex,
      files: files,
      totalSizeBytes: totalSize,
    );
  }

  @override
  Future<void> stopStream(String infoHash) async {
    _activeHashes.remove(infoHash);
    try {
      await _dio.post<dynamic>(
        '$_baseUrl/torrents',
        data: <String, dynamic>{'action': 'drop', 'hash': infoHash},
      );
    } on DioException {
      // Ignore network errors when tearing down playback.
    }
  }

  Future<
    ({String hash, Map<String, dynamic> payload, List<TorrentFileEntry> files})
  >
  _loadTorrent(String link, {String? title, String? posterUrl}) async {
    var payload = await _postTorrentAction(<String, dynamic>{
      'action': 'add',
      'link': link,
      if (title != null && title.isNotEmpty) 'title': title,
      if (posterUrl != null && posterUrl.isNotEmpty) 'poster': posterUrl,
      'save_to_db': false,
    });
    final serverHash = (payload['hash'] as String?)?.trim();
    final hash = serverHash == null || serverHash.isEmpty
        ? MagnetLink.resolveId(link)
        : serverHash;
    try {
      var files = _parseFiles(payload);
      // TorrServer can return from "add" before a magnet's metadata arrives.
      final timer = Stopwatch()..start();
      while (files.isEmpty && timer.elapsed < const Duration(seconds: 20)) {
        await Future<void>.delayed(const Duration(seconds: 1));
        payload = await _postTorrentAction(<String, dynamic>{
          'action': 'get',
          'hash': hash,
        });
        files = _parseFiles(payload);
      }
      if (files.isEmpty) {
        throw const TorrentEngineException('TorrServer file list timed out');
      }
      return (hash: hash, payload: payload, files: files);
    } catch (_) {
      if (!_activeHashes.contains(hash)) await stopStream(hash);
      rethrow;
    }
  }

  @override
  Future<TorrentStats?> getStats(String infoHash) async {
    try {
      final payload = await _postTorrentAction(<String, dynamic>{
        'action': 'get',
        'hash': infoHash,
      });
      return TorrentStats(
        infoHash: infoHash,
        downloadSpeedBytesPerSec:
            (payload['download_speed'] as num?)?.round() ?? 0,
        uploadSpeedBytesPerSec: (payload['upload_speed'] as num?)?.round() ?? 0,
        activePeers: (payload['active_peers'] as num?)?.toInt() ?? 0,
        totalPeers: (payload['total_peers'] as num?)?.toInt() ?? 0,
        preloadedBytes: (payload['preloaded_bytes'] as num?)?.toInt() ?? 0,
        totalSizeBytes: (payload['torrent_size'] as num?)?.toInt() ?? 0,
        downloadedBytes: (payload['bytes_read'] as num?)?.toInt() ?? 0,
        cacheUsedBytes: (payload['preloaded_bytes'] as num?)?.toInt() ?? 0,
        statusMessage: payload['stat_string'] as String?,
      );
    } on TorrentEngineException {
      return null;
    }
  }

  @override
  Future<void> updateLimits(TorrentLimits limits) async {
    _limits = limits;
    try {
      await _dio.post<dynamic>(
        '$_baseUrl/settings',
        data: <String, dynamic>{
          'action': 'set',
          'sets': <String, dynamic>{
            'DownloadRateLimit': _limits.downloadLimitKbps,
            'UploadRateLimit': _limits.uploadLimitKbps,
            'ConnectionsLimit': _limits.maxConnections,
          },
        },
      );
    } on DioException {
      // Some TorrServer builds reject partial settings updates; ignore safely.
    }
  }

  @override
  Future<int> getCacheSizeBytes() async {
    var total = 0;
    for (final hash in _activeHashes.toList(growable: false)) {
      final stats = await getStats(hash);
      if (stats != null) {
        total += stats.cacheUsedBytes;
      }
    }
    return total;
  }

  @override
  Future<void> clearCache() async {
    for (final hash in _activeHashes.toList(growable: false)) {
      await stopStream(hash);
    }
    _activeHashes.clear();
  }

  @override
  Future<void> dispose() async {
    await clearCache();
  }

  Future<Map<String, dynamic>> _postTorrentAction(
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _dio.post<dynamic>(
        '$_baseUrl/torrents',
        data: body,
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      if (data is Map) {
        return data.map((k, v) => MapEntry(k.toString(), v));
      }
      throw const TorrentEngineException(
        'TorrServer returned an unexpected response payload',
      );
    } on DioException catch (error) {
      throw TorrentEngineException(
        'TorrServer request failed: ${error.message ?? error.type.name}',
      );
    }
  }

  List<TorrentFileEntry> _parseFiles(Map<String, dynamic> payload) {
    final rawStats =
        payload['file_stats'] as List<dynamic>? ??
        (payload['data'] is Map<String, dynamic>
            ? (payload['data'] as Map<String, dynamic>)['file_stats']
                  as List<dynamic>?
            : null) ??
        const <dynamic>[];

    final files = <TorrentFileEntry>[];
    for (var i = 0; i < rawStats.length; i++) {
      final entry = rawStats[i];
      if (entry is! Map) continue;
      final map = entry.map((k, v) => MapEntry(k.toString(), v));
      final index = (map['id'] as num?)?.toInt() ?? (i + 1);
      final path = (map['path'] as String?) ?? 'file_$index';
      final sizeBytes = (map['length'] as num?)?.toInt() ?? 0;
      files.add(
        TorrentFileEntry(index: index, path: path, sizeBytes: sizeBytes),
      );
    }
    return files;
  }

  TorrentFileEntry? _pickFile(
    List<TorrentFileEntry> files,
    int requestedIndex,
  ) {
    if (files.isEmpty) return null;
    if (requestedIndex > 0) {
      for (final file in files) {
        if (file.index == requestedIndex) return file;
      }
    }
    final videos = files.where((f) => f.isVideo).toList(growable: false);
    if (videos.isNotEmpty) {
      videos.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
      return videos.first;
    }
    return files.first;
  }
}
