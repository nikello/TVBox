import 'package:dio/dio.dart';
import 'package:tvbox_player/core/parsers/release_metadata_parser.dart';
import 'package:tvbox_player/data/local/secure_credentials_storage.dart';
import 'package:tvbox_player/domain/models/torrent_item.dart';
import 'package:tvbox_player/domain/models/tracker_config.dart';
import 'package:tvbox_player/domain/torrent/torrent_engine.dart';
import 'package:tvbox_player/domain/tracker/tracker_provider.dart';

/// [TrackerProvider] adapter for Torznab-compatible indexers (Jackett / Prowlarr).
class TorznabTrackerProvider implements TrackerProvider {
  TorznabTrackerProvider({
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
      CatalogSection.movies => '2000',
      CatalogSection.series => '5000',
      _ => '2000,5000',
    };
    final result = await search(
      SearchQuery(query: '', category: category, page: filter.page),
    );
    return result.items;
  }

  @override
  Future<SearchResult> search(SearchQuery query) async {
    final creds =
        (_config.authConfig.mode != TrackerAuthMode.none ||
            _config.authConfig.requiresCredentials)
        ? await _credentialsStorage?.readTrackerCredentials(_config.id)
        : null;
    final apiKey = creds?.apiKey;
    final tParam = switch (query.category) {
      '2000' => 'movie',
      '5000' => 'tvsearch',
      _ => 'search',
    };

    final params = <String, dynamic>{
      't': tParam,
      if (query.query.trim().isNotEmpty) 'q': query.query.trim(),
      if (query.category != null && query.category!.isNotEmpty)
        'cat': query.category,
      if (apiKey != null && apiKey.isNotEmpty) 'apikey': apiKey,
      'offset': (query.page - 1) * query.limit,
      'limit': query.limit,
    };

    final xmlBody = await _getWithMirrorFailover(params);
    final items = parseTorznabXml(xmlBody, trackerId: _config.id);
    return SearchResult(
      trackerId: _config.id,
      items: items,
      hasMore: items.length >= query.limit,
    );
  }

  @override
  Future<TorrentSource> resolveTorrent(TorrentItem item) async {
    final uri = Uri.tryParse(item.magnetOrUrl);
    return TorrentSource(
      magnetOrUrl: item.magnetOrUrl,
      isTorrentFile:
          uri != null &&
          (uri.isScheme('http') || uri.isScheme('https')) &&
          !isVideoFileName(uri.path),
    );
  }

  @override
  Future<TrackerStatus> healthCheck() async {
    final creds =
        (_config.authConfig.mode != TrackerAuthMode.none ||
            _config.authConfig.requiresCredentials)
        ? await _credentialsStorage?.readTrackerCredentials(_config.id)
        : null;
    final apiKey = creds?.apiKey;
    final params = <String, dynamic>{
      't': 'caps',
      if (apiKey != null && apiKey.isNotEmpty) 'apikey': apiKey,
    };

    final sw = Stopwatch()..start();
    String? lastError;
    for (final baseUrl in _config.candidateUrls) {
      try {
        final response = await _dio.get<String>(
          _normalizeEndpoint(baseUrl),
          queryParameters: params,
          options: Options(
            receiveTimeout: Duration(milliseconds: _config.timeoutMs),
            sendTimeout: Duration(milliseconds: _config.timeoutMs),
          ),
        );
        sw.stop();
        final body = response.data ?? '';
        final errorMatch = RegExp(
          r'<error\s+[^>]*code="(\d+)"',
          caseSensitive: false,
        ).firstMatch(body);
        if (errorMatch != null) {
          final code = int.tryParse(errorMatch.group(1)!) ?? 0;
          if (code >= 100 && code < 200) {
            return TrackerStatus(
              trackerId: _config.id,
              state: TrackerHealthState.authError,
              checkedAt: DateTime.now(),
              latencyMs: sw.elapsedMilliseconds,
              activeBaseUrl: baseUrl,
              errorMessage: 'Torznab API key error ($code)',
            );
          }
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

  Future<String> _getWithMirrorFailover(Map<String, dynamic> params) async {
    Object? lastError;
    for (final baseUrl in _config.candidateUrls) {
      try {
        final response = await _dio.get<String>(
          _normalizeEndpoint(baseUrl),
          queryParameters: params,
          options: Options(
            receiveTimeout: Duration(milliseconds: _config.timeoutMs),
            sendTimeout: Duration(milliseconds: _config.timeoutMs),
          ),
        );
        final body = response.data;
        if (body != null && body.isNotEmpty) {
          return body;
        }
      } catch (error) {
        lastError = error;
      }
    }
    throw StateError(
      'All mirrors failed for ${_config.name}: ${lastError ?? "no response"}',
    );
  }

  String _normalizeEndpoint(String baseUrl) {
    final trimmed = baseUrl.trim();
    if (trimmed.endsWith('/api') || trimmed.endsWith('/torznab')) {
      return trimmed;
    }
    if (trimmed.endsWith('/')) {
      return '${trimmed}api';
    }
    return trimmed;
  }

  /// Parses Torznab RSS XML into normalized [TorrentItem]s.
  static List<TorrentItem> parseTorznabXml(
    String xml, {
    required String trackerId,
  }) {
    final itemRegex = RegExp(
      r'<item\b[^>]*>([\s\S]*?)</item>',
      caseSensitive: false,
    );
    final results = <TorrentItem>[];
    var index = 0;

    for (final match in itemRegex.allMatches(xml)) {
      index++;
      final block = match.group(1)!;
      final title = _unescapeXml(_extractTag(block, 'title') ?? '').trim();
      if (title.isEmpty) continue;

      final link = _unescapeXml(_extractTag(block, 'link') ?? '').trim();
      final guid = _unescapeXml(_extractTag(block, 'guid') ?? '').trim();
      final pubDateRaw = _extractTag(block, 'pubDate')?.trim();
      final sizeTag = _extractTag(block, 'size')?.trim();

      final enclosureUrl = _extractAttr(block, 'enclosure', 'url');
      final enclosureLen = _extractAttr(block, 'enclosure', 'length');

      final attrs = _extractTorznabAttrs(block);
      final magnet = attrs['magneturl'] ?? '';
      final magnetOrUrl = magnet.isNotEmpty
          ? _unescapeXml(magnet)
          : (enclosureUrl != null && enclosureUrl.isNotEmpty
                ? _unescapeXml(enclosureUrl)
                : link);
      if (magnetOrUrl.isEmpty) continue;

      final parsed = ReleaseMetadataParser.parseTitle(title);
      final sizeBytes =
          int.tryParse(attrs['size'] ?? '') ??
          int.tryParse(sizeTag ?? '') ??
          int.tryParse(enclosureLen ?? '') ??
          0;
      final seeders = int.tryParse(attrs['seeders'] ?? '') ?? 0;
      final totalPeers = int.tryParse(attrs['peers'] ?? '');
      final leechers =
          int.tryParse(attrs['leechers'] ?? '') ??
          (totalPeers != null && totalPeers >= seeders
              ? totalPeers - seeders
              : 0);

      results.add(
        TorrentItem(
          id: guid.isNotEmpty ? guid : '${trackerId}_$index',
          trackerId: trackerId,
          title: title,
          magnetOrUrl: magnetOrUrl,
          sizeBytes: sizeBytes,
          seeders: seeders,
          peers: leechers,
          quality: parsed.qualitySummary,
          audioTracks: parsed.audioTracks,
          publishDate: _parsePubDate(pubDateRaw),
          detailsUrl: link.isNotEmpty ? link : null,
        ),
      );
    }

    return results;
  }

  static String? _extractTag(String block, String tag) {
    final cdataRegex = RegExp(
      '<$tag\\b[^>]*><!\\[CDATA\\[([\\s\\S]*?)\\]\\]></$tag>',
      caseSensitive: false,
    );
    final cdataMatch = cdataRegex.firstMatch(block);
    if (cdataMatch != null) return cdataMatch.group(1);

    final plainRegex = RegExp(
      '<$tag\\b[^>]*>([\\s\\S]*?)</$tag>',
      caseSensitive: false,
    );
    return plainRegex.firstMatch(block)?.group(1);
  }

  static String? _extractAttr(String block, String tag, String attr) {
    final regex = RegExp(
      '<$tag\\b[^>]*\\b$attr=["\']([^"\']*)["\']',
      caseSensitive: false,
    );
    return regex.firstMatch(block)?.group(1);
  }

  static Map<String, String> _extractTorznabAttrs(String block) {
    final map = <String, String>{};
    final attrRegex = RegExp(
      r'<(?:torznab|newznab):attr\b([^>]*)/?>',
      caseSensitive: false,
    );
    final nameRegex = RegExp(r'''\bname=["']([^"']+)["']''');
    final valueRegex = RegExp(r'''\bvalue=["']([^"']*)["']''');

    for (final match in attrRegex.allMatches(block)) {
      final rawAttrs = match.group(1)!;
      final name = nameRegex.firstMatch(rawAttrs)?.group(1)?.toLowerCase();
      final value = valueRegex.firstMatch(rawAttrs)?.group(1);
      if (name != null && value != null) {
        map[name] = value;
      }
    }
    return map;
  }

  static DateTime? _parsePubDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final iso = DateTime.tryParse(raw);
    if (iso != null) return iso;
    // Basic RFC-1123 fallback: e.g. "Mon, 07 Dec 2026 12:00:00 +0000"
    final match = RegExp(
      r'\b(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})\s+(\d{2}):(\d{2}):(\d{2})',
    ).firstMatch(raw);
    if (match == null) return null;
    const months = <String, int>{
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };
    final month = months[match.group(2)!.toLowerCase()];
    if (month == null) return null;
    return DateTime.utc(
      int.parse(match.group(3)!),
      month,
      int.parse(match.group(1)!),
      int.parse(match.group(4)!),
      int.parse(match.group(5)!),
      int.parse(match.group(6)!),
    );
  }

  static String _unescapeXml(String input) {
    return input
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
  }
}
