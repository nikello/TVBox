import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tvbox_player/data/local/app_settings_repository.dart';
import 'package:tvbox_player/data/torrent/embedded_torrent_engine.dart';
import 'package:tvbox_player/data/torrent/torr_server_engine.dart';
import 'package:tvbox_player/domain/models/app_settings.dart';
import 'package:tvbox_player/domain/torrent/torrent_engine.dart';

/// Shared [Dio] HTTP client provider used by network repositories and engines.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

/// Coordinates the active [TorrentEngine] implementation ([EmbeddedTorrentEngine]
/// or [TorrServerEngine]) and applies [AppSettings] limits reactively.
class TorrentEngineCoordinator implements TorrentEngine {
  TorrentEngineCoordinator({
    required EmbeddedTorrentEngine embeddedEngine,
    required TorrServerEngine torrServerEngine,
    required AppSettings initialSettings,
  }) : _mode = initialSettings.engineMode {
    _embeddedEngine = embeddedEngine;
    _torrServerEngine = torrServerEngine;
  }

  late final EmbeddedTorrentEngine _embeddedEngine;
  late final TorrServerEngine _torrServerEngine;
  TorrentEngineMode _mode;

  TorrentEngine get activeEngine => _mode == TorrentEngineMode.torrServer
      ? _torrServerEngine
      : _embeddedEngine;

  TorrentEngine engineForSource(String link) {
    final uri = Uri.tryParse(link);
    if (uri != null &&
        (uri.isScheme('https') || uri.isScheme('http')) &&
        isVideoFileName(uri.path)) {
      return _embeddedEngine;
    }
    return activeEngine;
  }

  TorrentEngineMode get mode => _mode;

  Future<void> syncSettings(AppSettings settings) async {
    _mode = settings.engineMode;
    _torrServerEngine.updateBaseUrl(settings.torrServerUrl);
    final limits = TorrentLimits(
      downloadLimitKbps: settings.downloadLimitKbps,
      uploadLimitKbps: settings.uploadLimitKbps,
      maxConnections: settings.maxConnections,
      cacheLimitMb: settings.cacheLimitMb,
      cachePath: settings.cachePath,
      autoClearCache: settings.autoClearCache,
    );
    await _embeddedEngine.updateLimits(limits);
    if (_mode == TorrentEngineMode.torrServer) {
      await _torrServerEngine.updateLimits(limits);
    }
  }

  @override
  Future<EngineHealth> healthCheck() => activeEngine.healthCheck();

  @override
  Future<List<TorrentFileEntry>> listFiles(String magnetOrUrl) =>
      activeEngine.listFiles(magnetOrUrl);

  @override
  Future<TorrentStreamSession> startStream(
    String magnetOrUrl, {
    int fileIndex = 0,
    bool isTorrentFile = false,
    String? title,
    String? posterUrl,
  }) => activeEngine.startStream(
    magnetOrUrl,
    fileIndex: fileIndex,
    isTorrentFile: isTorrentFile,
    title: title,
    posterUrl: posterUrl,
  );

  @override
  Future<void> stopStream(String infoHash) => activeEngine.stopStream(infoHash);

  @override
  Future<TorrentStats?> getStats(String infoHash) =>
      activeEngine.getStats(infoHash);

  @override
  Future<void> updateLimits(TorrentLimits limits) =>
      activeEngine.updateLimits(limits);

  @override
  Future<int> getCacheSizeBytes() => activeEngine.getCacheSizeBytes();

  @override
  Future<void> clearCache() => activeEngine.clearCache();

  @override
  Future<void> dispose() async {
    await _embeddedEngine.dispose();
    await _torrServerEngine.dispose();
  }
}

/// Global [TorrentEngineCoordinator] kept in sync with [appSettingsProvider].
final torrentEngineProvider = Provider<TorrentEngineCoordinator>((ref) {
  final dio = ref.watch(dioProvider);
  final settings = ref.read(appSettingsProvider).value ?? const AppSettings();

  final embedded = EmbeddedTorrentEngine(
    dio: dio,
    initialLimits: TorrentLimits(
      downloadLimitKbps: settings.downloadLimitKbps,
      uploadLimitKbps: settings.uploadLimitKbps,
      maxConnections: settings.maxConnections,
      cacheLimitMb: settings.cacheLimitMb,
      cachePath: settings.cachePath,
      autoClearCache: settings.autoClearCache,
    ),
  );
  final torrServer = TorrServerEngine(
    baseUrl: settings.torrServerUrl,
    dio: dio,
  );

  final coordinator = TorrentEngineCoordinator(
    embeddedEngine: embedded,
    torrServerEngine: torrServer,
    initialSettings: settings,
  );

  ref.listen<AsyncValue<AppSettings>>(appSettingsProvider, (_, next) {
    final value = next.value;
    if (value != null) {
      unawaited(coordinator.syncSettings(value));
    }
  });

  ref.onDispose(() {
    unawaited(coordinator.dispose());
  });

  return coordinator;
});
