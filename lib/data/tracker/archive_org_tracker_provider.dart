import 'package:dio/dio.dart';
import 'package:tvbox_player/core/parsers/release_metadata_parser.dart';
import 'package:tvbox_player/domain/models/media_item.dart';
import 'package:tvbox_player/domain/models/torrent_item.dart';
import 'package:tvbox_player/domain/models/tracker_config.dart';
import 'package:tvbox_player/domain/tracker/tracker_provider.dart';

/// Built-in preset [TrackerProvider] backed by Internet Archive's open public
/// video & feature film catalog (`archive.org`).
///
/// Works out of the box without API keys and resolves real `.torrent` files
/// and direct MP4 streams for immediate testing and open-domain viewing.
class ArchiveOrgTrackerProvider implements TrackerProvider {
  ArchiveOrgTrackerProvider({required this._config, required this._dio});

  final TrackerConfig _config;
  final Dio _dio;

  @override
  TrackerConfig get config => _config;

  @override
  Future<List<TorrentItem>> getCatalog(CatalogFilter filter) async =>
      (await fetchCatalogWithMetadata(filter)).items;

  Future<SearchResult> fetchCatalogWithMetadata(CatalogFilter filter) async {
    final collectionQuery = switch (filter.section) {
      CatalogSection.movies =>
        'mediatype:(movies) AND collection:(feature_films)',
      CatalogSection.series =>
        'mediatype:(movies) AND (subject:series OR subject:animation)',
      CatalogSection.latest => 'mediatype:(movies) AND collection:(opensource_movies OR feature_films)',
      CatalogSection.popular => 'mediatype:(movies) AND collection:(opensource_movies OR feature_films)',
    };

    return _queryArchive(
      q: collectionQuery,
      sort: filter.section == CatalogSection.latest
          ? 'publicdate desc'
          : 'downloads desc',
      page: filter.page,
      limit: 24,
    );
  }

  @override
  Future<SearchResult> search(SearchQuery query) async {
    final raw = query.query.trim();
    final q = raw.isEmpty
        ? 'mediatype:(movies) AND collection:(feature_films)'
        : 'mediatype:(movies) AND ($raw)';
    return _queryArchive(
      q: q,
      sort: 'downloads desc',
      page: query.page,
      limit: query.limit,
    );
  }

  @override
  Future<TorrentSource> resolveTorrent(TorrentItem item) async {
    // Attempt to resolve a direct MP4 file from Archive.org metadata so the
    // built-in HTTP Range player can stream it immediately without an external
    // TorrServer instance, falling back to the `.torrent` URL otherwise.
    final id = item.id;
    final cleanBase = _config.baseUrl.endsWith('/')
        ? _config.baseUrl.substring(0, _config.baseUrl.length - 1)
        : _config.baseUrl;

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '$cleanBase/metadata/$id',
        options: Options(
          receiveTimeout: Duration(milliseconds: _config.timeoutMs),
        ),
      );
      final files =
          response.data?['files'] as List<dynamic>? ?? const <dynamic>[];
      String? mp4Name;
      for (final file in files) {
        if (file is! Map) continue;
        final name = file['name']?.toString() ?? '';
        if (name.toLowerCase().endsWith('.mp4')) {
          mp4Name = name;
          break;
        }
      }
      if (mp4Name != null) {
        return TorrentSource(
          magnetOrUrl:
              '$cleanBase/download/$id/${Uri.encodeComponent(mp4Name)}',
        );
      }
    } on DioException {
      // Fallback to .torrent link below.
    }

    return TorrentSource(magnetOrUrl: item.magnetOrUrl);
  }

  @override
  Future<TrackerStatus> healthCheck() async {
    final sw = Stopwatch()..start();
    try {
      final response = await _dio.get<dynamic>(
        '${_config.baseUrl}/advancedsearch.php',
        queryParameters: const <String, dynamic>{
          'q': 'mediatype:(movies)',
          'rows': 1,
          'output': 'json',
        },
        options: Options(
          receiveTimeout: Duration(milliseconds: _config.timeoutMs),
          sendTimeout: Duration(milliseconds: _config.timeoutMs),
        ),
      );
      sw.stop();
      return TrackerStatus(
        trackerId: _config.id,
        state: (response.statusCode ?? 500) < 400
            ? TrackerHealthState.online
            : TrackerHealthState.unreachable,
        checkedAt: DateTime.now(),
        latencyMs: sw.elapsedMilliseconds,
        activeBaseUrl: _config.baseUrl,
      );
    } catch (error) {
      sw.stop();
      return TrackerStatus(
        trackerId: _config.id,
        state: TrackerHealthState.unreachable,
        checkedAt: DateTime.now(),
        latencyMs: sw.elapsedMilliseconds,
        errorMessage: error.toString(),
      );
    }
  }

  Future<SearchResult> _queryArchive({
    required String q,
    required String sort,
    required int page,
    required int limit,
  }) async {
    final cleanBase = _config.baseUrl.endsWith('/')
        ? _config.baseUrl.substring(0, _config.baseUrl.length - 1)
        : _config.baseUrl;

    final response = await _dio.get<Map<String, dynamic>>(
      '$cleanBase/advancedsearch.php',
      queryParameters: <String, dynamic>{
        'q': q,
        'fl[]': <String>[
          'identifier',
          'title',
          'year',
          'description',
          'item_size',
          'publicdate',
        ],
        'sort[]': sort,
        'rows': limit,
        'page': page,
        'output': 'json',
      },
      options: Options(
        receiveTimeout: Duration(milliseconds: _config.timeoutMs),
      ),
    );

    final body = response.data?['response'];
    if (body is! Map<String, dynamic>) {
      return SearchResult(trackerId: _config.id, items: const <TorrentItem>[]);
    }

    final docs = body['docs'] as List<dynamic>? ?? const <dynamic>[];
    final numFound = (body['numFound'] as num?)?.toInt();

    final torrents = <TorrentItem>[];
    final mediaItems = <MediaItem>[];

    for (final rawDoc in docs) {
      if (rawDoc is! Map) continue;
      final doc = rawDoc.map((k, v) => MapEntry(k.toString(), v));
      final id = doc['identifier']?.toString().trim() ?? '';
      final title = doc['title']?.toString().trim() ?? '';
      if (id.isEmpty || title.isEmpty) continue;

      final year = int.tryParse(doc['year']?.toString() ?? '');
      final sizeBytes = (doc['item_size'] as num?)?.toInt() ?? 0;
      final description = doc['description'] is List
          ? (doc['description'] as List<dynamic>).join(' ')
          : doc['description']?.toString();
      final pubDate = DateTime.tryParse(doc['publicdate']?.toString() ?? '');
      final parsed = ReleaseMetadataParser.parseTitle(title);

      final torrentUrl = '$cleanBase/download/$id/${id}_archive.torrent';
      final detailsUrl = '$cleanBase/details/$id';
      final posterUrl = '$cleanBase/services/img/$id';

      torrents.add(
        TorrentItem(
          id: id,
          trackerId: _config.id,
          title: year != null && !title.contains('$year')
              ? '$title ($year)'
              : title,
          magnetOrUrl: torrentUrl,
          sizeBytes: sizeBytes,
          quality: parsed.qualitySummary,
          audioTracks: parsed.audioTracks,
          publishDate: pubDate,
          detailsUrl: detailsUrl,
        ),
      );

      mediaItems.add(
        MediaItem(
          id: '${_config.id}:$id',
          title: title,
          year: year ?? parsed.year,
          posterUrl: posterUrl,
          backdropUrl: posterUrl,
          description: description,
        ),
      );
    }

    return SearchResult(
      trackerId: _config.id,
      items: torrents,
      mediaItems: mediaItems,
      hasMore: numFound != null && (page * limit) < numFound,
      totalCount: numFound,
    );
  }
}
