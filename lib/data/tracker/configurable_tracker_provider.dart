import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:tvbox_player/core/parsers/release_metadata_parser.dart';
import 'package:tvbox_player/data/local/secure_credentials_storage.dart';
import 'package:tvbox_player/domain/models/torrent_item.dart';
import 'package:tvbox_player/domain/models/tracker_config.dart';
import 'package:tvbox_player/domain/tracker/tracker_provider.dart';

/// Declarative [TrackerProvider] for user-configured web or JSON trackers.
///
/// Uses [TrackerConfig.searchUrlTemplate] (supporting `{baseUrl}`, `{query}`,
/// `{page}`, `{category}`) and [TrackerConfig.selectors] to extract releases
/// from HTML tables/cards or JSON payloads without rebuilding the app.
class ConfigurableTrackerProvider implements TrackerProvider {
  ConfigurableTrackerProvider({
    required this._config,
    required this._dio,
    this._credentialsStorage,
  });

  final TrackerConfig _config;
  final Dio _dio;
  final SecureCredentialsStorage? _credentialsStorage;

  @override
  TrackerConfig get config => _config;

  @override
  Future<List<TorrentItem>> getCatalog(CatalogFilter filter) async {
    final category = switch (filter.section) {
      CatalogSection.movies => 'movies',
      CatalogSection.series => 'series',
      _ => 'all',
    };
    final result = await search(
      SearchQuery(query: filter.genre ?? '', category: category, page: filter.page),
    );
    return result.items;
  }

  @override
  Future<SearchResult> search(SearchQuery query) async {
    final template =
        _config.searchUrlTemplate ?? '{baseUrl}/search?q={query}&page={page}';
    final headers = await _buildAuthHeaders();
    final response = await _fetchWithMirrors(
      template: template,
      query: query,
      headers: headers,
    );

    final format = (_config.selectors['format'] ?? '').toLowerCase();
    final trimmed = response.body.trimLeft();
    final isJson =
        format == 'json' || trimmed.startsWith('{') || trimmed.startsWith('[');

    final items = isJson
        ? parseJsonResults(
            response.body,
            trackerId: _config.id,
            baseUrl: response.activeBaseUrl,
            selectors: _config.selectors,
          )
        : parseHtmlResults(
            response.body,
            trackerId: _config.id,
            baseUrl: response.activeBaseUrl,
            selectors: _config.selectors,
          );

    return SearchResult(
      trackerId: _config.id,
      items: items,
      hasMore: items.length >= query.limit,
    );
  }

  @override
  Future<TorrentSource> resolveTorrent(TorrentItem item) async {
    final headers = await _buildAuthHeaders();
    if (item.magnetOrUrl.startsWith('magnet:') || item.detailsUrl == null) {
      return TorrentSource(magnetOrUrl: item.magnetOrUrl, headers: headers);
    }

    try {
      final response = await _dio.get<String>(
        item.detailsUrl!,
        options: Options(
          headers: headers,
          receiveTimeout: Duration(milliseconds: _config.timeoutMs),
        ),
      );
      final body = response.data ?? '';
      final magnetMatch = RegExp(
        r'magnet:\?xt=urn:btih:[A-Za-z0-9]+[^"\s<>]*',
        caseSensitive: false,
      ).firstMatch(body);
      if (magnetMatch != null) {
        return TorrentSource(
          magnetOrUrl: magnetMatch.group(0)!.replaceAll('&amp;', '&'),
          headers: headers,
        );
      }
    } on DioException {
      // Fallback to existing magnetOrUrl.
    }

    return TorrentSource(magnetOrUrl: item.magnetOrUrl, headers: headers);
  }

  @override
  Future<TrackerStatus> healthCheck() async {
    final headers = await _buildAuthHeaders();
    final sw = Stopwatch()..start();
    String? lastError;

    for (final baseUrl in _config.candidateUrls) {
      try {
        final response = await _dio.get<dynamic>(
          baseUrl,
          options: Options(
            headers: headers,
            receiveTimeout: Duration(milliseconds: _config.timeoutMs),
            sendTimeout: Duration(milliseconds: _config.timeoutMs),
          ),
        );
        sw.stop();
        final status = response.statusCode ?? 200;
        if (status == 401 || status == 403) {
          return TrackerStatus(
            trackerId: _config.id,
            state: TrackerHealthState.authError,
            checkedAt: DateTime.now(),
            latencyMs: sw.elapsedMilliseconds,
            activeBaseUrl: baseUrl,
            errorMessage: 'HTTP $status',
          );
        }
        return TrackerStatus(
          trackerId: _config.id,
          state: TrackerHealthState.online,
          checkedAt: DateTime.now(),
          latencyMs: sw.elapsedMilliseconds,
          activeBaseUrl: baseUrl,
        );
      } on DioException catch (error) {
        final status = error.response?.statusCode ?? 0;
        if (status == 401 || status == 403) {
          sw.stop();
          return TrackerStatus(
            trackerId: _config.id,
            state: TrackerHealthState.authError,
            checkedAt: DateTime.now(),
            latencyMs: sw.elapsedMilliseconds,
            activeBaseUrl: baseUrl,
            errorMessage: 'HTTP $status',
          );
        }
        lastError = error.message ?? error.type.name;
      } catch (error) {
        lastError = error.toString();
      }
    }

    sw.stop();
    return TrackerStatus(
      trackerId: _config.id,
      state: TrackerHealthState.unreachable,
      checkedAt: DateTime.now(),
      latencyMs: sw.elapsedMilliseconds,
      errorMessage: lastError ?? 'Unreachable',
    );
  }

  Future<Map<String, String>> _buildAuthHeaders() async {
    if (_config.authConfig.mode == TrackerAuthMode.none &&
        !_config.authConfig.requiresCredentials) {
      return const <String, String>{};
    }
    final creds = await _credentialsStorage?.readTrackerCredentials(_config.id);
    if (creds == null || creds.isEmpty) return const <String, String>{};

    final headers = <String, String>{};
    if (creds.cookie != null && creds.cookie!.isNotEmpty) {
      headers['Cookie'] = creds.cookie!;
    }
    if (creds.apiKey != null && creds.apiKey!.isNotEmpty) {
      final headerName = _config.authConfig.headerName ?? 'X-Api-Key';
      headers[headerName] = creds.apiKey!;
    }
    if (creds.username != null &&
        creds.username!.isNotEmpty &&
        creds.password != null) {
      final basic = base64Encode(
        utf8.encode('${creds.username}:${creds.password}'),
      );
      headers['Authorization'] = 'Basic $basic';
    }
    return headers;
  }

  Future<({String body, String activeBaseUrl})> _fetchWithMirrors({
    required String template,
    required SearchQuery query,
    required Map<String, String> headers,
  }) async {
    Object? lastError;
    for (final baseUrl in _config.candidateUrls) {
      final cleanBase = baseUrl.endsWith('/')
          ? baseUrl.substring(0, baseUrl.length - 1)
          : baseUrl;
      final url = template
          .replaceAll('{baseUrl}', cleanBase)
          .replaceAll('{query}', Uri.encodeQueryComponent(query.query.trim()))
          .replaceAll('{page}', '${query.page}')
          .replaceAll(
            '{category}',
            Uri.encodeQueryComponent(query.category ?? ''),
          );

      try {
        final response = await _dio.get<String>(
          url,
          options: Options(
            headers: headers,
            receiveTimeout: Duration(milliseconds: _config.timeoutMs),
            sendTimeout: Duration(milliseconds: _config.timeoutMs),
          ),
        );
        if (response.data != null) {
          return (body: response.data!, activeBaseUrl: cleanBase);
        }
      } catch (error) {
        lastError = error;
      }
    }

    throw StateError(
      'All mirrors failed for ${_config.name}: ${lastError ?? "no response"}',
    );
  }

  /// Parses JSON search responses using dotted-path [selectors].
  static List<TorrentItem> parseJsonResults(
    String rawJson, {
    required String trackerId,
    required String baseUrl,
    Map<String, String> selectors = const <String, String>{},
  }) {
    final decoded = jsonDecode(rawJson);
    final rowPath = selectors['row'] ?? 'results';

    List<dynamic> rows;
    if (decoded is List<dynamic>) {
      rows = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final extracted = _readDotted(decoded, rowPath);
      if (extracted is List<dynamic>) {
        rows = extracted;
      } else {
        rows = const <dynamic>[];
      }
    } else {
      rows = const <dynamic>[];
    }

    final titleKey = selectors['title'] ?? 'title';
    final magnetKey = selectors['magnet'] ?? 'magnet';
    final torrentKey = selectors['torrentUrl'] ?? 'torrentUrl';
    final detailsKey = selectors['detailsUrl'] ?? 'detailsUrl';
    final sizeKey = selectors['sizeText'] ?? 'size';
    final seedersKey = selectors['seeders'] ?? 'seeders';
    final leechersKey = selectors['leechers'] ?? 'leechers';

    final items = <TorrentItem>[];
    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      if (row is! Map) continue;
      final map = row.map((k, v) => MapEntry(k.toString(), v));

      final title = (_readDotted(map, titleKey) ?? '').toString().trim();
      if (title.isEmpty) continue;

      final magnet = (_readDotted(map, magnetKey) ?? '').toString().trim();
      final torrentUrl = (_readDotted(map, torrentKey) ?? '').toString().trim();
      final detailsRaw = (_readDotted(map, detailsKey) ?? '').toString().trim();
      final source = magnet.isNotEmpty
          ? magnet
          : _resolveRelativeUrl(baseUrl, torrentUrl);
      if (source.isEmpty) continue;

      final rawSize = _readDotted(map, sizeKey);
      final sizeBytes = rawSize is num
          ? rawSize.toInt()
          : ReleaseMetadataParser.parseSizeBytes(rawSize?.toString());
      final seeders = _toInt(_readDotted(map, seedersKey));
      final leechers = _toInt(_readDotted(map, leechersKey));
      final parsed = ReleaseMetadataParser.parseTitle(title);

      items.add(
        TorrentItem(
          id: (map['id'] ?? '${trackerId}_$i').toString(),
          trackerId: trackerId,
          title: title,
          magnetOrUrl: source,
          sizeBytes: sizeBytes,
          seeders: seeders,
          peers: leechers,
          quality: parsed.qualitySummary,
          audioTracks: parsed.audioTracks,
          detailsUrl: detailsRaw.isNotEmpty
              ? _resolveRelativeUrl(baseUrl, detailsRaw)
              : null,
        ),
      );
    }
    return items;
  }

  /// Lightweight declarative HTML row parser supporting CSS class/tag selectors
  /// like `tr.torrent-row`, `td.title a`, `a.magnet@href`, `td.seeds`.
  static List<TorrentItem> parseHtmlResults(
    String html, {
    required String trackerId,
    required String baseUrl,
    Map<String, String> selectors = const <String, String>{},
  }) {
    final rowSelector = selectors['row'] ?? 'tr';
    final blocks = _extractBlocksBySelector(html, rowSelector);

    final titleSel = selectors['title'] ?? 'td.title a';
    final detailsSel = selectors['detailsUrl'] ?? 'td.title a@href';
    final magnetSel = selectors['magnet'] ?? 'a.magnet@href';
    final torrentSel = selectors['torrentUrl'] ?? 'a.dl@href';
    final sizeSel = selectors['sizeText'] ?? 'td.size';
    final seedersSel = selectors['seeders'] ?? 'td.seeds';
    final leechersSel = selectors['leechers'] ?? 'td.leech';

    final items = <TorrentItem>[];
    for (var i = 0; i < blocks.length; i++) {
      final rowHtml = blocks[i];
      final title = _extractField(rowHtml, titleSel).trim();
      if (title.isEmpty) continue;

      final magnet = _extractField(rowHtml, magnetSel).trim();
      final torrentUrl = _extractField(rowHtml, torrentSel).trim();
      final detailsUrl = _extractField(rowHtml, detailsSel).trim();

      final rawSource = magnet.isNotEmpty ? magnet : torrentUrl;
      if (rawSource.isEmpty && detailsUrl.isEmpty) continue;

      final resolvedSource = rawSource.startsWith('magnet:')
          ? rawSource.replaceAll('&amp;', '&')
          : _resolveRelativeUrl(
              baseUrl,
              rawSource.isNotEmpty ? rawSource : detailsUrl,
            );

      final sizeBytes = ReleaseMetadataParser.parseSizeBytes(
        _extractField(rowHtml, sizeSel),
      );
      final seeders = _toInt(_extractField(rowHtml, seedersSel));
      final leechers = _toInt(_extractField(rowHtml, leechersSel));
      final parsed = ReleaseMetadataParser.parseTitle(title);

      items.add(
        TorrentItem(
          id: '${trackerId}_html_$i',
          trackerId: trackerId,
          title: title,
          magnetOrUrl: resolvedSource,
          sizeBytes: sizeBytes,
          seeders: seeders,
          peers: leechers,
          quality: parsed.qualitySummary,
          audioTracks: parsed.audioTracks,
          detailsUrl: detailsUrl.isNotEmpty
              ? _resolveRelativeUrl(baseUrl, detailsUrl)
              : null,
        ),
      );
    }

    return items;
  }

  static List<String> _extractBlocksBySelector(String html, String selector) {
    final parts = selector.trim().split(RegExp(r'\s+'));
    final target = parts.last;
    final parsed = _parseSimpleSelector(target);
    final tag = parsed.tag ?? 'tr';

    final regex = parsed.className == null
        ? RegExp('<$tag\\b[^>]*>([\\s\\S]*?)</$tag>', caseSensitive: false)
        : RegExp(
            '<$tag\\b[^>]*\\bclass=["\'][^"\']*\\b${RegExp.escape(parsed.className!)}\\b[^"\']*["\'][^>]*>([\\s\\S]*?)</$tag>',
            caseSensitive: false,
          );

    return regex
        .allMatches(html)
        .map((m) => m.group(1) ?? '')
        .toList(growable: false);
  }

  static String _extractField(String rowHtml, String selector) {
    final atIndex = selector.lastIndexOf('@');
    final attrName = atIndex >= 0 ? selector.substring(atIndex + 1).trim() : null;
    final pathPart = atIndex >= 0 ? selector.substring(0, atIndex).trim() : selector;

    var scope = rowHtml;
    final segments = pathPart.split(RegExp(r'\s+')).where((s) => s.isNotEmpty);
    String lastTag = '*';

    for (final seg in segments) {
      final parsed = _parseSimpleSelector(seg);
      final tag = parsed.tag ?? '[a-zA-Z0-9]+';
      lastTag = tag;
      final pattern = parsed.className == null
          ? RegExp('<$tag\\b([^>]*)>([\\s\\S]*?)</$tag>', caseSensitive: false)
          : RegExp(
              '<$tag\\b([^>]*\\bclass=["\'][^"\']*\\b${RegExp.escape(parsed.className!)}\\b[^"\']*["\'][^>]*)>([\\s\\S]*?)</$tag>',
              caseSensitive: false,
            );
      final match = pattern.firstMatch(scope);
      if (match == null) return '';

      if (attrName != null && seg == segments.last) {
        final attrs = match.group(1) ?? '';
        final attrMatch = RegExp(
          '\\b${RegExp.escape(attrName)}=["\']([^"\']*)["\']',
          caseSensitive: false,
        ).firstMatch(attrs);
        return _stripTags(attrMatch?.group(1) ?? '');
      }
      scope = match.group(2) ?? '';
    }

    if (attrName != null && lastTag == '*') return '';
    return _stripTags(scope);
  }

  static ({String? tag, String? className}) _parseSimpleSelector(String raw) {
    final dotIndex = raw.indexOf('.');
    if (dotIndex < 0) return (tag: raw, className: null);
    final tag = raw.substring(0, dotIndex);
    final cls = raw.substring(dotIndex + 1);
    return (
      tag: tag.isEmpty ? null : tag,
      className: cls.isEmpty ? null : cls,
    );
  }

  static String _stripTags(String input) {
    return input
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static Object? _readDotted(Map<String, dynamic> map, String path) {
    Object? current = map;
    for (final key in path.split('.')) {
      if (current is Map<String, dynamic>) {
        current = current[key];
      } else if (current is Map) {
        current = current[key];
      } else {
        return null;
      }
    }
    return current;
  }

  static int _toInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) {
      final digits = RegExp(r'\d+').firstMatch(raw)?.group(0);
      if (digits != null) return int.tryParse(digits) ?? 0;
    }
    return 0;
  }

  static String _resolveRelativeUrl(String baseUrl, String target) {
    if (target.isEmpty) return '';
    if (target.startsWith('http://') ||
        target.startsWith('https://') ||
        target.startsWith('magnet:')) {
      return target;
    }
    return Uri.parse(baseUrl).resolve(target).toString();
  }
}
