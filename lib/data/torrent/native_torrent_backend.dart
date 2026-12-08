import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tvbox_player/core/torrent/magnet_link.dart';
import 'package:tvbox_player/domain/torrent/torrent_engine.dart';

const _assetId = 'package:tvbox_player/torrent_engine';

@Native<Pointer<Utf8> Function(Pointer<Utf8>)>(
  assetId: _assetId,
  symbol: 'TvBoxTorrentCommand',
)
external Pointer<Utf8> _torrentCommand(Pointer<Utf8> payload);

@Native<Void Function(Pointer<Utf8>)>(
  assetId: _assetId,
  symbol: 'TvBoxFreeString',
)
external void _freeString(Pointer<Utf8> value);

Future<Map<String, Object?>> _call(Map<String, Object?> request) =>
    Isolate.run(() => _callSync(request));

Map<String, Object?> _callSync(Map<String, Object?> request) {
  final input = jsonEncode(request).toNativeUtf8();
  try {
    final result = _torrentCommand(input);
    try {
      final values = jsonDecode(result.toDartString()) as Map<String, Object?>;
      final error = values['error'];
      if (error is String) throw TorrentEngineException(error);
      return values;
    } finally {
      _freeString(result);
    }
  } finally {
    malloc.free(input);
  }
}

/// Resolves torrents through the bundled Go engine and its loopback server.
class NativeTorrentBackend {
  NativeTorrentBackend(this._limits);

  static bool supportsSource(String source) {
    final uri = Uri.tryParse(source.trim());
    if (uri == null) return false;
    if (uri.isScheme('magnet')) {
      final seeds = uri.queryParametersAll['ws'] ?? const <String>[];
      return !seeds.any((seed) => seed.trim().isNotEmpty);
    }
    return (uri.isScheme('http') ||
            uri.isScheme('https') ||
            !uri.hasScheme ||
            File(source).isAbsolute) &&
        uri.path.toLowerCase().endsWith('.torrent');
  }

  TorrentLimits _limits;
  bool _disposed = false;
  final _sessions = <String, Future<_NativeSession>>{};

  Future<List<TorrentFileEntry>> listFiles(String source) async {
    final pending = _sessions[MagnetLink.resolveId(source)];
    if (pending != null) return (await pending).files;
    final session = await _open(source);
    try {
      return session.files;
    } finally {
      await _close(session);
    }
  }

  Future<TorrentStreamSession> startStream(
    String source, {
    required int fileIndex,
    required String? title,
  }) async {
    final infoHash = MagnetLink.resolveId(source);
    final pending = _sessions.putIfAbsent(infoHash, () => _open(source));
    final _NativeSession session;
    try {
      session = await pending;
    } catch (_) {
      if (identical(_sessions[infoHash], pending)) {
        await stopStream(infoHash);
      }
      rethrow;
    }
    if (!identical(_sessions[infoHash], pending)) {
      throw const TorrentEngineException('Torrent stream was stopped');
    }
    final file = session.files.firstWhere(
      (file) => file.index == fileIndex,
      orElse: () => session.files.first,
    );
    final sessionTitle = title?.trim();
    return TorrentStreamSession(
      infoHash: infoHash,
      title: sessionTitle == null || sessionTitle.isEmpty
          ? file.fileName
          : sessionTitle,
      streamUrl: session.url.resolve('${file.index}'),
      fileIndex: file.index,
      files: session.files,
      totalSizeBytes: file.sizeBytes,
    );
  }

  bool hasSession(String infoHash) => _sessions.containsKey(infoHash);

  Future<void> stopStream(String infoHash) async {
    final pending = _sessions.remove(infoHash);
    final session = await pending?.then<_NativeSession?>(
      (session) => session,
      onError: (Object _) => null,
    );
    if (session != null) await _close(session);
  }

  Future<TorrentStats?> getStats(String infoHash) async {
    final pending = _sessions[infoHash];
    if (pending == null) return null;
    final session = await pending;
    try {
      final values = await _call({'action': 'stats', 'id': session.id});
      return TorrentStats(
        infoHash: infoHash,
        activePeers: values['activePeers'] as int,
        totalPeers: values['totalPeers'] as int,
        downloadedBytes: values['downloadedBytes'] as int,
        totalSizeBytes: session.files.fold(
          0,
          (size, file) => size + file.sizeBytes,
        ),
        statusMessage: 'Embedded P2P',
      );
    } on TorrentEngineException {
      if (!identical(_sessions[infoHash], pending)) return null;
      rethrow;
    }
  }

  Future<void> updateLimits(TorrentLimits limits) async {
    _limits = limits;
    await Future.wait([
      for (final MapEntry(key: hash, value: pending) in _sessions.entries)
        _updateSessionLimits(hash, pending),
    ]);
  }

  Future<void> dispose() async {
    _disposed = true;
    await Future.wait(_sessions.keys.toList().map(stopStream));
  }

  Future<void> _updateSessionLimits(
    String infoHash,
    Future<_NativeSession> pending,
  ) async {
    final session = await pending.then<_NativeSession?>(
      (session) => session,
      onError: (Object _) => null,
    );
    if (session == null || !identical(_sessions[infoHash], pending)) return;
    try {
      await _call({'action': 'limits', 'id': session.id, ..._transferLimits});
    } on TorrentEngineException {
      if (identical(_sessions[infoHash], pending)) rethrow;
    }
  }

  Map<String, int> get _transferLimits => {
    'downloadKiB': _limits.downloadLimitKbps,
    'uploadKiB': _limits.uploadLimitKbps,
    'maxConnections': _limits.maxConnections,
  };

  Future<_NativeSession> _open(String source) async {
    if (_disposed) {
      throw const TorrentEngineException('Torrent engine has been disposed');
    }
    if (!Platform.isAndroid &&
        !Platform.isMacOS &&
        !Platform.isLinux &&
        Abi.current() != Abi.windowsX64) {
      throw const TorrentEngineException(
        'Native P2P is unavailable on this platform. Use TorrServer mode.',
      );
    }
    final limits = _limits;
    final directory = limits.cachePath.isEmpty
        ? await getTemporaryDirectory()
        : Directory(limits.cachePath);
    await directory.create(recursive: true);
    final result = await _call({
      'action': 'open',
      'source': source.trim(),
      'cachePath': directory.path,
      'cacheBytes': limits.cacheLimitMb * 1024 * 1024,
      ..._transferLimits,
    });
    final files = (result['files'] as List<Object?>)
        .cast<Map<String, Object?>>()
        .map(
          (entry) => TorrentFileEntry(
            index: entry['index'] as int,
            path: entry['path'] as String,
            sizeBytes: entry['size'] as int,
          ),
        );
    return _NativeSession(
      id: result['id'] as String,
      url: Uri.parse(result['url'] as String),
      files: List.unmodifiable(files),
    );
  }

  Future<void> _close(_NativeSession session) async {
    await _call({'action': 'close', 'id': session.id});
  }
}

class _NativeSession {
  const _NativeSession({
    required this.id,
    required this.url,
    required this.files,
  });

  final String id;
  final Uri url;
  final List<TorrentFileEntry> files;
}
