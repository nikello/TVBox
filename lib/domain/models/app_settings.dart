import 'package:flutter/foundation.dart';

/// Torrent streaming backend mode.
enum TorrentEngineMode { embedded, torrServer }

/// UI layout adaptation preference.
enum UiLayoutMode { auto, tv, mobile }

/// Persistent application settings.
@immutable
class AppSettings {
  const AppSettings({
    this.activeTrackerIds = const <String>[],
    this.languageCode = 'system',
    this.downloadLimitKbps = 0,
    this.uploadLimitKbps = 1024,
    this.maxConnections = 45,
    this.cacheLimitMb = 1024,
    this.cachePath = '',
    this.autoClearCache = true,
    this.engineMode = TorrentEngineMode.embedded,
    this.torrServerUrl = 'http://127.0.0.1:8090',
    this.hwDecoding = true,
    this.defaultAudioLang = 'ru',
    this.defaultSubLang = 'off',
    this.uiMode = UiLayoutMode.auto,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final activeIds =
        json['activeTrackerIds'] as List<dynamic>? ?? const <dynamic>[];
    final engineRaw = json['engineMode'] as String? ?? 'embedded';
    final uiModeRaw = json['uiMode'] as String? ?? 'auto';

    return AppSettings(
      activeTrackerIds: activeIds
          .map((e) => e.toString())
          .toList(growable: false),
      languageCode: json['languageCode'] as String? ?? 'system',
      downloadLimitKbps: json['downloadLimitKbps'] as int? ?? 0,
      uploadLimitKbps: json['uploadLimitKbps'] as int? ?? 1024,
      maxConnections: json['maxConnections'] as int? ?? 45,
      cacheLimitMb: json['cacheLimitMb'] as int? ?? 1024,
      cachePath: json['cachePath'] as String? ?? '',
      autoClearCache: json['autoClearCache'] as bool? ?? true,
      engineMode: TorrentEngineMode.values.firstWhere(
        (v) => v.name == engineRaw,
        orElse: () => TorrentEngineMode.embedded,
      ),
      torrServerUrl:
          json['torrServerUrl'] as String? ?? 'http://127.0.0.1:8090',
      hwDecoding: json['hwDecoding'] as bool? ?? true,
      defaultAudioLang: json['defaultAudioLang'] as String? ?? 'ru',
      defaultSubLang: json['defaultSubLang'] as String? ?? 'off',
      uiMode: UiLayoutMode.values.firstWhere(
        (v) => v.name == uiModeRaw,
        orElse: () => UiLayoutMode.auto,
      ),
    );
  }

  /// Active tracker IDs used for catalog and search.
  final List<String> activeTrackerIds;

  /// Language code: `'system'`, `'ru'`, or `'en'`.
  final String languageCode;

  /// Download speed limit in KB/s (`0` means unlimited).
  final int downloadLimitKbps;

  /// Upload speed limit in KB/s (`0` means unlimited).
  final int uploadLimitKbps;

  /// Maximum simultaneous peer connections.
  final int maxConnections;

  /// Maximum disk/RAM cache size in megabytes.
  final int cacheLimitMb;

  /// Custom directory path for torrent cache (empty uses app default cache dir).
  final String cachePath;

  /// Whether to purge temporary torrent chunks when leaving the player.
  final bool autoClearCache;

  /// Streaming backend selection (embedded native engine vs external TorrServer).
  final TorrentEngineMode engineMode;

  /// External TorrServer base URL.
  final String torrServerUrl;

  /// Enable hardware-accelerated video decoding in `media_kit`.
  final bool hwDecoding;

  /// Preferred audio language code (`'ru'`, `'en'`, `'original'`, etc.).
  final String defaultAudioLang;

  /// Preferred subtitle language code (`'off'`, `'ru'`, `'en'`).
  final String defaultSubLang;

  /// UI layout mode override (`auto`, `tv`, `mobile`).
  final UiLayoutMode uiMode;

  AppSettings copyWith({
    List<String>? activeTrackerIds,
    String? languageCode,
    int? downloadLimitKbps,
    int? uploadLimitKbps,
    int? maxConnections,
    int? cacheLimitMb,
    String? cachePath,
    bool? autoClearCache,
    TorrentEngineMode? engineMode,
    String? torrServerUrl,
    bool? hwDecoding,
    String? defaultAudioLang,
    String? defaultSubLang,
    UiLayoutMode? uiMode,
  }) {
    return AppSettings(
      activeTrackerIds: activeTrackerIds ?? this.activeTrackerIds,
      languageCode: languageCode ?? this.languageCode,
      downloadLimitKbps: downloadLimitKbps ?? this.downloadLimitKbps,
      uploadLimitKbps: uploadLimitKbps ?? this.uploadLimitKbps,
      maxConnections: maxConnections ?? this.maxConnections,
      cacheLimitMb: cacheLimitMb ?? this.cacheLimitMb,
      cachePath: cachePath ?? this.cachePath,
      autoClearCache: autoClearCache ?? this.autoClearCache,
      engineMode: engineMode ?? this.engineMode,
      torrServerUrl: torrServerUrl ?? this.torrServerUrl,
      hwDecoding: hwDecoding ?? this.hwDecoding,
      defaultAudioLang: defaultAudioLang ?? this.defaultAudioLang,
      defaultSubLang: defaultSubLang ?? this.defaultSubLang,
      uiMode: uiMode ?? this.uiMode,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'activeTrackerIds': activeTrackerIds,
    'languageCode': languageCode,
    'downloadLimitKbps': downloadLimitKbps,
    'uploadLimitKbps': uploadLimitKbps,
    'maxConnections': maxConnections,
    'cacheLimitMb': cacheLimitMb,
    'cachePath': cachePath,
    'autoClearCache': autoClearCache,
    'engineMode': engineMode.name,
    'torrServerUrl': torrServerUrl,
    'hwDecoding': hwDecoding,
    'defaultAudioLang': defaultAudioLang,
    'defaultSubLang': defaultSubLang,
    'uiMode': uiMode.name,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettings &&
          runtimeType == other.runtimeType &&
          listEquals(activeTrackerIds, other.activeTrackerIds) &&
          languageCode == other.languageCode &&
          downloadLimitKbps == other.downloadLimitKbps &&
          uploadLimitKbps == other.uploadLimitKbps &&
          maxConnections == other.maxConnections &&
          cacheLimitMb == other.cacheLimitMb &&
          cachePath == other.cachePath &&
          autoClearCache == other.autoClearCache &&
          engineMode == other.engineMode &&
          torrServerUrl == other.torrServerUrl &&
          hwDecoding == other.hwDecoding &&
          defaultAudioLang == other.defaultAudioLang &&
          defaultSubLang == other.defaultSubLang &&
          uiMode == other.uiMode;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(activeTrackerIds),
    languageCode,
    downloadLimitKbps,
    uploadLimitKbps,
    maxConnections,
    cacheLimitMb,
    cachePath,
    autoClearCache,
    engineMode,
    torrServerUrl,
    hwDecoding,
    defaultAudioLang,
    defaultSubLang,
    uiMode,
  );
}
