import 'package:flutter/foundation.dart';

/// Normalized release attributes extracted from a raw torrent title.
@immutable
class ParsedReleaseMetadata {
  const ParsedReleaseMetadata({
    required this.cleanTitle,
    this.year,
    this.resolution,
    this.videoFormats = const <String>[],
    this.source,
    this.audioTracks = const <String>[],
    this.season,
    this.episode,
  });

  final String cleanTitle;
  final int? year;
  final String? resolution;
  final List<String> videoFormats;
  final String? source;
  final List<String> audioTracks;
  final int? season;
  final int? episode;

  String? get qualitySummary {
    final parts = <String>[
      ?resolution,
      ...videoFormats,
      ?source,
    ];
    if (parts.isEmpty) return null;
    return parts.join(' ');
  }

  List<String> get badges => <String>[
    ?resolution,
    ...videoFormats,
    ?source,
    ...audioTracks,
  ];
}

/// Extracts structured quality, codec, audio, year, and byte-size metadata
/// from raw tracker titles and size labels.
abstract final class ReleaseMetadataParser {
  static final RegExp _yearRegex = RegExp(r'\b(19[2-9]\d|20[0-3]\d)\b');
  static final RegExp _seasonEpisodeRegex = RegExp(
    r'\bS(\d{1,2})[\s._-]*E(\d{1,3})\b',
    caseSensitive: false,
  );
  static final RegExp _altSeasonEpisodeRegex = RegExp(
    r'\b(\d{1,2})x(\d{1,3})\b',
    caseSensitive: false,
  );

  static ParsedReleaseMetadata parseTitle(String rawTitle) {
    final normalized = rawTitle.replaceAll('\n', ' ').trim();

    String? resolution;
    if (RegExp(r'\b(2160p|4K|UHD)\b', caseSensitive: false)
        .hasMatch(normalized)) {
      resolution = '2160p';
    } else if (RegExp(r'\b1080[pi]\b', caseSensitive: false)
        .hasMatch(normalized)) {
      resolution = '1080p';
    } else if (RegExp(r'\b720p\b', caseSensitive: false).hasMatch(normalized)) {
      resolution = '720p';
    } else if (RegExp(r'\b480p\b', caseSensitive: false).hasMatch(normalized)) {
      resolution = '480p';
    }

    final videoFormats = <String>[];
    if (RegExp(r'\b(HEVC|x265|H\.?265)\b', caseSensitive: false)
        .hasMatch(normalized)) {
      videoFormats.add('HEVC');
    } else if (RegExp(r'\b(AVC|x264|H\.?264)\b', caseSensitive: false)
        .hasMatch(normalized)) {
      videoFormats.add('AVC');
    } else if (RegExp(r'\bAV1\b', caseSensitive: false).hasMatch(normalized)) {
      videoFormats.add('AV1');
    }
    if (RegExp(r'\b(HDR10\+?|HDR)\b', caseSensitive: false)
        .hasMatch(normalized)) {
      videoFormats.add('HDR');
    }
    if (RegExp(r'\b(Dolby[\s._-]?Vision|DV|DoVi)\b', caseSensitive: false)
        .hasMatch(normalized)) {
      videoFormats.add('DV');
    }

    String? source;
    if (RegExp(r'\bBD[\s._-]?Remux\b', caseSensitive: false)
        .hasMatch(normalized)) {
      source = 'BDRemux';
    } else if (RegExp(r'\bWEB[\s._-]?DL\b', caseSensitive: false)
        .hasMatch(normalized)) {
      source = 'WEB-DL';
    } else if (RegExp(r'\bWEBRip\b', caseSensitive: false)
        .hasMatch(normalized)) {
      source = 'WEBRip';
    } else if (RegExp(r'\bBDRip\b', caseSensitive: false)
        .hasMatch(normalized)) {
      source = 'BDRip';
    } else if (RegExp(r'\bBlu[\s._-]?Ray\b', caseSensitive: false)
        .hasMatch(normalized)) {
      source = 'BluRay';
    }

    final audioTracks = <String>[];
    if (RegExp(r'\b(RUS|Russian|Dub|Дубляж)\b', caseSensitive: false)
        .hasMatch(normalized)) {
      audioTracks.add('RUS');
    }
    if (RegExp(r'\b(MVO|Многоголос)\b', caseSensitive: false)
        .hasMatch(normalized)) {
      audioTracks.add('MVO');
    }
    if (RegExp(r'\b(AVO|Авторск)\b', caseSensitive: false)
        .hasMatch(normalized)) {
      audioTracks.add('AVO');
    }
    if (RegExp(r'\b(ENG|English|Original|Оригинал)\b', caseSensitive: false)
        .hasMatch(normalized)) {
      audioTracks.add('ENG');
    }
    if (RegExp(r'\b(Sub|Subtitles|Субтитры)\b', caseSensitive: false)
        .hasMatch(normalized)) {
      audioTracks.add('Sub');
    }

    int? season;
    int? episode;
    final seMatch =
        _seasonEpisodeRegex.firstMatch(normalized) ??
        _altSeasonEpisodeRegex.firstMatch(normalized);
    if (seMatch != null) {
      season = int.tryParse(seMatch.group(1)!);
      episode = int.tryParse(seMatch.group(2)!);
    }

    final yearMatches = _yearRegex.allMatches(normalized).toList(growable: false);
    int? year;
    var cutIndex = normalized.length;
    if (yearMatches.isNotEmpty) {
      year = int.tryParse(yearMatches.first.group(1)!);
      if (yearMatches.first.start > 2) {
        cutIndex = yearMatches.first.start;
      }
    }
    if (seMatch != null && seMatch.start > 2 && seMatch.start < cutIndex) {
      cutIndex = seMatch.start;
    }

    final techMatch = RegExp(
      r'[\(\[\|]|(\b(2160p|1080[pi]|720p|480p|4K|UHD|BDRemux|WEB-DL|WEBRip|BDRip|BluRay|HEVC|x265|x264)\b)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (techMatch != null && techMatch.start > 2 && techMatch.start < cutIndex) {
      cutIndex = techMatch.start;
    }

    var cleanTitle = normalized.substring(0, cutIndex);
    cleanTitle = cleanTitle
        .replaceAll(RegExp(r'[._]+'), ' ')
        .replaceAll(RegExp(r'[\(\[\-\/\|]+$'), '')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
    if (cleanTitle.isEmpty) {
      cleanTitle = normalized.replaceAll(RegExp(r'[._]+'), ' ').trim();
    }

    return ParsedReleaseMetadata(
      cleanTitle: cleanTitle,
      year: year,
      resolution: resolution,
      videoFormats: List<String>.unmodifiable(videoFormats),
      source: source,
      audioTracks: List<String>.unmodifiable(audioTracks),
      season: season,
      episode: episode,
    );
  }

  /// Parses human-readable sizes (`"14.5 GB"`, `"1,4 ГБ"`, `"700 MB"`) or raw
  /// numeric byte counts into integer bytes.
  static int parseSizeBytes(String? rawSize) {
    if (rawSize == null) return 0;
    final trimmed = rawSize.trim();
    if (trimmed.isEmpty) return 0;

    final plainBytes = int.tryParse(trimmed);
    if (plainBytes != null) return plainBytes < 0 ? 0 : plainBytes;

    final match = RegExp(
      r'([\d]+(?:[.,]\d+)?)\s*([KMGT]?i?B|[КМГТ]?Б)?',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (match == null) return 0;

    final value = double.tryParse(match.group(1)!.replaceAll(',', '.'));
    if (value == null) return 0;

    final unit = (match.group(2) ?? 'B').toUpperCase();
    final multiplier = switch (unit) {
      'KB' || 'KIB' || 'КБ' => 1024.0,
      'MB' || 'MIB' || 'МБ' => 1024.0 * 1024.0,
      'GB' || 'GIB' || 'ГБ' => 1024.0 * 1024.0 * 1024.0,
      'TB' || 'TIB' || 'ТБ' => 1024.0 * 1024.0 * 1024.0 * 1024.0,
      _ => 1.0,
    };

    return (value * multiplier).round();
  }

  /// Formats [bytes] into a compact human-readable label (e.g. `14.2 GB`).
  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    const units = <String>['B', 'KB', 'MB', 'GB', 'TB'];
    var value = bytes.toDouble();
    var unitIndex = 0;
    while (value >= 1024 && unitIndex < units.length - 1) {
      value /= 1024;
      unitIndex++;
    }
    final formatted = unitIndex == 0
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(value >= 10 ? 1 : 2);
    return '$formatted ${units[unitIndex]}';
  }
}
