import 'package:flutter/foundation.dart';

/// Video extensions recognized when filtering torrent contents.
const Set<String> kVideoFileExtensions = <String>{
  '.mkv',
  '.mp4',
  '.avi',
  '.mov',
  '.m4v',
  '.ts',
  '.m2ts',
  '.webm',
  '.flv',
  '.wmv',
  '.mpg',
  '.mpeg',
};

/// Returns whether [path] looks like a playable video file by extension.
bool isVideoFileName(String path) {
  final lower = path.toLowerCase();
  for (final ext in kVideoFileExtensions) {
    if (lower.endsWith(ext)) return true;
  }
  return false;
}

/// A single file inside a torrent or media bundle.
@immutable
class TorrentFileEntry {
  const TorrentFileEntry({
    required this.index,
    required this.path,
    required this.sizeBytes,
  });

  final int index;
  final String path;
  final int sizeBytes;

  bool get isVideo => isVideoFileName(path);

  String get fileName {
    final normalized = path.replaceAll('\\', '/');
    final slashIndex = normalized.lastIndexOf('/');
    return slashIndex >= 0 ? normalized.substring(slashIndex + 1) : normalized;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TorrentFileEntry &&
          runtimeType == other.runtimeType &&
          index == other.index &&
          path == other.path &&
          sizeBytes == other.sizeBytes;

  @override
  int get hashCode => Object.hash(index, path, sizeBytes);
}

/// Active streaming session returned by [TorrentEngine.startStream].
@immutable
class TorrentStreamSession {
  const TorrentStreamSession({
    required this.infoHash,
    required this.title,
    required this.streamUrl,
    required this.fileIndex,
    required this.files,
    required this.totalSizeBytes,
    this.isReady = true,
  });

  final String infoHash;
  final String title;
  final Uri streamUrl;
  final int fileIndex;
  final List<TorrentFileEntry> files;
  final int totalSizeBytes;
  final bool isReady;

  TorrentFileEntry? get activeFile {
    for (final file in files) {
      if (file.index == fileIndex) return file;
    }
    return files.isNotEmpty ? files.first : null;
  }
}

/// Live transfer and buffer telemetry for an active torrent stream.
@immutable
class TorrentStats {
  const TorrentStats({
    required this.infoHash,
    this.downloadSpeedBytesPerSec = 0,
    this.uploadSpeedBytesPerSec = 0,
    this.activePeers = 0,
    this.totalPeers = 0,
    this.preloadedBytes = 0,
    this.totalSizeBytes = 0,
    this.downloadedBytes = 0,
    this.cacheUsedBytes = 0,
    this.statusMessage,
  });

  final String infoHash;
  final int downloadSpeedBytesPerSec;
  final int uploadSpeedBytesPerSec;
  final int activePeers;
  final int totalPeers;
  final int preloadedBytes;
  final int totalSizeBytes;
  final int downloadedBytes;
  final int cacheUsedBytes;
  final String? statusMessage;

  double get progressFraction {
    if (totalSizeBytes <= 0) return 0;
    return (downloadedBytes / totalSizeBytes).clamp(0.0, 1.0);
  }
}

/// Runtime limits and cache parameters applied to [TorrentEngine].
@immutable
class TorrentLimits {
  const TorrentLimits({
    this.downloadLimitKbps = 0,
    this.uploadLimitKbps = 1024,
    this.maxConnections = 45,
    this.cacheLimitMb = 1024,
    this.cachePath = '',
    this.autoClearCache = true,
  });

  final int downloadLimitKbps;
  final int uploadLimitKbps;
  final int maxConnections;
  final int cacheLimitMb;
  final String cachePath;
  final bool autoClearCache;
}

/// Connectivity and runtime status of a [TorrentEngine].
@immutable
class EngineHealth {
  const EngineHealth({
    required this.isReachable,
    required this.engineName,
    this.latencyMs,
    this.version,
    this.errorMessage,
  });

  final bool isReachable;
  final String engineName;
  final int? latencyMs;
  final String? version;
  final String? errorMessage;
}

/// Exception thrown by [TorrentEngine] implementations on recoverable errors.
class TorrentEngineException implements Exception {
  const TorrentEngineException(this.message);

  final String message;

  @override
  String toString() => 'TorrentEngineException: $message';
}

/// Unified streaming backend contract implemented by [EmbeddedTorrentEngine]
/// and [TorrServerEngine].
abstract class TorrentEngine {
  Future<EngineHealth> healthCheck();

  Future<List<TorrentFileEntry>> listFiles(String magnetOrUrl);

  /// Use [isTorrentFile] for URLs that return metainfo without a .torrent suffix.
  Future<TorrentStreamSession> startStream(
    String magnetOrUrl, {
    int fileIndex = 0,
    bool isTorrentFile = false,
    String? title,
    String? posterUrl,
  });

  Future<void> stopStream(String infoHash);

  Future<TorrentStats?> getStats(String infoHash);

  Future<void> updateLimits(TorrentLimits limits);

  Future<int> getCacheSizeBytes();

  Future<void> clearCache();

  Future<void> dispose();
}
