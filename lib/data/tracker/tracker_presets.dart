import 'package:tvbox_player/domain/models/tracker_config.dart';

/// Built-in tracker presets seeded on first launch.
abstract final class TrackerPresets {
  static const String archiveOrgId = 'preset_archive_org';
  static const String jackettTemplateId = 'preset_torznab_jackett';
  static const String customWebTemplateId = 'preset_custom_web';

  static const List<TrackerConfig> defaults = <TrackerConfig>[
    TrackerConfig(
      id: archiveOrgId,
      name: 'Archive.org Open Cinema',
      baseUrl: 'https://archive.org',
      priority: 100,
      language: 'en',
      categories: <String>['movies', 'series', 'documentary'],
      timeoutMs: 12000,
    ),
    TrackerConfig(
      id: jackettTemplateId,
      name: 'Jackett / Prowlarr (Torznab)',
      baseUrl: 'http://127.0.0.1:9117/api/v2.0/indexers/all/results/torznab/',
      type: TrackerType.torznab,
      authConfig: TrackerAuthConfig(
        mode: TrackerAuthMode.apiKey,
        requiresCredentials: true,
      ),
      isEnabled: false,
      priority: 80,
      categories: <String>['movies', 'series'],
    ),
    TrackerConfig(
      id: customWebTemplateId,
      name: 'Custom JSON / Web Indexer',
      baseUrl: 'https://tracker.example.org',
      type: TrackerType.customWeb,
      isEnabled: false,
      priority: 50,
      categories: <String>['movies', 'series'],
      searchUrlTemplate: '{baseUrl}/search?q={query}&page={page}',
      selectors: <String, String>{
        'row': 'table.torrents tr',
        'title': 'td.title a',
        'detailsUrl': 'td.title a@href',
        'magnet': 'a.magnet@href',
        'sizeText': 'td.size',
        'seeders': 'td.seeds',
        'leechers': 'td.leech',
      },
    ),
  ];
}
