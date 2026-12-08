import 'package:flutter/foundation.dart';

/// Supported tracker source types.
enum TrackerType { preset, customWeb, torznab }

/// Authentication mode required by a tracker.
enum TrackerAuthMode { none, apiKey, credentials, cookie }

/// Non-secret authentication metadata stored alongside [TrackerConfig].
///
/// Sensitive values (API key, password, cookies) are stored separately in
/// secure storage keyed by tracker ID.
@immutable
class TrackerAuthConfig {
  const TrackerAuthConfig({
    this.mode = TrackerAuthMode.none,
    this.requiresCredentials = false,
    this.headerName,
  });

  factory TrackerAuthConfig.fromJson(Map<String, dynamic> json) {
    final modeRaw = json['mode'] as String? ?? 'none';
    final mode = TrackerAuthMode.values.firstWhere(
      (value) => value.name == modeRaw,
      orElse: () => TrackerAuthMode.none,
    );
    return TrackerAuthConfig(
      mode: mode,
      requiresCredentials: json['requiresCredentials'] as bool? ?? false,
      headerName: json['headerName'] as String?,
    );
  }

  final TrackerAuthMode mode;
  final bool requiresCredentials;
  final String? headerName;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'mode': mode.name,
    'requiresCredentials': requiresCredentials,
    if (headerName != null) 'headerName': headerName,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackerAuthConfig &&
          runtimeType == other.runtimeType &&
          mode == other.mode &&
          requiresCredentials == other.requiresCredentials &&
          headerName == other.headerName;

  @override
  int get hashCode => Object.hash(mode, requiresCredentials, headerName);
}

/// Configuration of a torrent tracker provider.
@immutable
class TrackerConfig {
  const TrackerConfig({
    required this.id,
    required this.name,
    required this.baseUrl,
    this.mirrors = const <String>[],
    this.type = TrackerType.preset,
    this.authConfig = const TrackerAuthConfig(),
    this.isEnabled = true,
    this.priority = 0,
    this.language = 'ru',
    this.categories = const <String>[],
    this.rateLimitMs = 500,
    this.timeoutMs = 10000,
    this.searchUrlTemplate,
    this.selectors = const <String, String>{},
  });

  factory TrackerConfig.fromJson(Map<String, dynamic> json) {
    final typeRaw = json['type'] as String? ?? 'preset';
    final type = switch (typeRaw) {
      'custom_web' || 'customWeb' || 'custom' => TrackerType.customWeb,
      'torznab' => TrackerType.torznab,
      _ => TrackerType.preset,
    };

    final rawMirrors = json['mirrors'] as List<dynamic>? ?? const <dynamic>[];
    final rawCategories =
        json['categories'] as List<dynamic>? ?? const <dynamic>[];
    final rawSelectors =
        json['selectors'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final authJson =
        json['authConfig'] as Map<String, dynamic>? ??
        json['auth'] as Map<String, dynamic>?;

    return TrackerConfig(
      id: json['id'] as String,
      name: json['name'] as String,
      baseUrl: json['baseUrl'] as String,
      mirrors: rawMirrors.map((e) => e.toString()).toList(growable: false),
      type: type,
      authConfig: authJson != null
          ? TrackerAuthConfig.fromJson(authJson)
          : const TrackerAuthConfig(),
      isEnabled: json['isEnabled'] as bool? ?? json['enabled'] as bool? ?? true,
      priority: json['priority'] as int? ?? 0,
      language: json['language'] as String? ?? 'ru',
      categories: rawCategories
          .map((e) => e.toString())
          .toList(growable: false),
      rateLimitMs: json['rateLimitMs'] as int? ?? 500,
      timeoutMs: json['timeoutMs'] as int? ?? 10000,
      searchUrlTemplate: json['searchUrlTemplate'] as String?,
      selectors: rawSelectors.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  final String id;
  final String name;
  final String baseUrl;
  final List<String> mirrors;
  final TrackerType type;
  final TrackerAuthConfig authConfig;
  final bool isEnabled;
  final int priority;
  final String language;
  final List<String> categories;
  final int rateLimitMs;
  final int timeoutMs;
  final String? searchUrlTemplate;
  final Map<String, String> selectors;

  /// All candidate URLs starting with [baseUrl] followed by [mirrors].
  List<String> get candidateUrls => <String>[baseUrl, ...mirrors];

  TrackerConfig copyWith({
    String? id,
    String? name,
    String? baseUrl,
    List<String>? mirrors,
    TrackerType? type,
    TrackerAuthConfig? authConfig,
    bool? isEnabled,
    int? priority,
    String? language,
    List<String>? categories,
    int? rateLimitMs,
    int? timeoutMs,
    String? searchUrlTemplate,
    Map<String, String>? selectors,
  }) {
    return TrackerConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      baseUrl: baseUrl ?? this.baseUrl,
      mirrors: mirrors ?? this.mirrors,
      type: type ?? this.type,
      authConfig: authConfig ?? this.authConfig,
      isEnabled: isEnabled ?? this.isEnabled,
      priority: priority ?? this.priority,
      language: language ?? this.language,
      categories: categories ?? this.categories,
      rateLimitMs: rateLimitMs ?? this.rateLimitMs,
      timeoutMs: timeoutMs ?? this.timeoutMs,
      searchUrlTemplate: searchUrlTemplate ?? this.searchUrlTemplate,
      selectors: selectors ?? this.selectors,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'baseUrl': baseUrl,
    'mirrors': mirrors,
    'type': type.name,
    'authConfig': authConfig.toJson(),
    'isEnabled': isEnabled,
    'priority': priority,
    'language': language,
    'categories': categories,
    'rateLimitMs': rateLimitMs,
    'timeoutMs': timeoutMs,
    if (searchUrlTemplate != null) 'searchUrlTemplate': searchUrlTemplate,
    if (selectors.isNotEmpty) 'selectors': selectors,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackerConfig &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          baseUrl == other.baseUrl &&
          listEquals(mirrors, other.mirrors) &&
          type == other.type &&
          authConfig == other.authConfig &&
          isEnabled == other.isEnabled &&
          priority == other.priority &&
          language == other.language &&
          listEquals(categories, other.categories) &&
          rateLimitMs == other.rateLimitMs &&
          timeoutMs == other.timeoutMs &&
          searchUrlTemplate == other.searchUrlTemplate &&
          mapEquals(selectors, other.selectors);

  @override
  int get hashCode => Object.hash(
    id,
    name,
    baseUrl,
    Object.hashAll(mirrors),
    type,
    authConfig,
    isEnabled,
    priority,
    language,
    Object.hashAll(categories),
    rateLimitMs,
    timeoutMs,
    searchUrlTemplate,
    Object.hashAll(selectors.entries),
  );
}
