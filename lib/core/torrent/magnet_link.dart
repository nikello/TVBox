import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Parsed representation of a BitTorrent `magnet:` URI.
@immutable
class MagnetLink {
  const MagnetLink({
    required this.infoHash,
    required this.rawUri,
    this.displayName,
    this.exactLength,
    this.trackers = const <String>[],
    this.webSeeds = const <String>[],
    this.exactSource,
  });

  /// Lowercase 40-character hex BitTorrent info-hash (`btih`).
  final String infoHash;
  final String rawUri;
  final String? displayName;
  final int? exactLength;
  final List<String> trackers;
  final List<String> webSeeds;
  final String? exactSource;

  /// Returns `true` if [value] starts with the `magnet:` scheme.
  static bool isMagnetUri(String value) =>
      value.trimLeft().toLowerCase().startsWith('magnet:');

  /// Parses [uriString] into a [MagnetLink].
  ///
  /// Supports both 40-character hex and 32-character Base32 `urn:btih:` hashes.
  /// Throws [FormatException] when the URI is not a valid magnet link with a
  /// supported `btih` exact topic (`xt`).
  factory MagnetLink.parse(String uriString) {
    final trimmed = uriString.trim();
    if (!isMagnetUri(trimmed)) {
      throw FormatException('Not a magnet URI: $uriString');
    }

    final uri = Uri.parse(trimmed);
    final params = uri.queryParametersAll;

    final xts = params['xt'] ?? const <String>[];
    String? rawHash;
    for (final xt in xts) {
      final lower = xt.toLowerCase();
      if (lower.startsWith('urn:btih:')) {
        rawHash = xt.substring('urn:btih:'.length).trim();
        break;
      }
    }

    if (rawHash == null || rawHash.isEmpty) {
      throw const FormatException('Magnet URI is missing urn:btih infohash');
    }

    final normalizedHash = normalizeInfoHash(rawHash);
    final dnList = params['dn'];
    final xlList = params['xl'];
    final trList = params['tr'] ?? const <String>[];
    final wsList = params['ws'] ?? const <String>[];
    final xsList = params['xs'];

    final displayName = (dnList != null && dnList.isNotEmpty)
        ? dnList.first.trim()
        : null;
    final exactLength = (xlList != null && xlList.isNotEmpty)
        ? int.tryParse(xlList.first.trim())
        : null;

    return MagnetLink(
      infoHash: normalizedHash,
      rawUri: trimmed,
      displayName: (displayName != null && displayName.isNotEmpty)
          ? displayName
          : null,
      exactLength: exactLength,
      trackers: trList
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false),
      webSeeds: wsList
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false),
      exactSource: (xsList != null && xsList.isNotEmpty)
          ? xsList.first.trim()
          : null,
    );
  }

  /// Normalizes a 40-char hex or 32-char Base32 info-hash to lowercase hex.
  static String normalizeInfoHash(String rawHash) {
    final clean = rawHash.trim();
    final hexPattern = RegExp(r'^[0-9a-fA-F]{40}$');
    if (hexPattern.hasMatch(clean)) {
      return clean.toLowerCase();
    }

    final base32Pattern = RegExp(r'^[A-Za-z2-7]{32}$');
    if (base32Pattern.hasMatch(clean)) {
      final bytes = _decodeBase32(clean.toUpperCase());
      return bytes
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join()
          .toLowerCase();
    }

    throw FormatException('Unsupported btih infohash format: $rawHash');
  }

  /// Derives a stable 40-char hex identifier for either a magnet link or URL.
  static String resolveId(String magnetOrUrl) {
    if (isMagnetUri(magnetOrUrl)) {
      try {
        return MagnetLink.parse(magnetOrUrl).infoHash;
      } on FormatException {
        // Fall through to deterministic hash below.
      }
    }
    return _stableHexHash(magnetOrUrl);
  }

  /// Reconstructs a canonical magnet URI string.
  String toUriString() {
    final buffer = StringBuffer('magnet:?xt=urn:btih:$infoHash');
    if (displayName != null && displayName!.isNotEmpty) {
      buffer.write('&dn=${Uri.encodeQueryComponent(displayName!)}');
    }
    if (exactLength != null && exactLength! > 0) {
      buffer.write('&xl=$exactLength');
    }
    for (final tracker in trackers) {
      buffer.write('&tr=${Uri.encodeQueryComponent(tracker)}');
    }
    for (final seed in webSeeds) {
      buffer.write('&ws=${Uri.encodeQueryComponent(seed)}');
    }
    if (exactSource != null && exactSource!.isNotEmpty) {
      buffer.write('&xs=${Uri.encodeQueryComponent(exactSource!)}');
    }
    return buffer.toString();
  }

  static List<int> _decodeBase32(String input) {
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
    var buffer = 0;
    var bitsLeft = 0;
    final output = <int>[];

    for (var i = 0; i < input.length; i++) {
      final charIndex = alphabet.indexOf(input[i]);
      if (charIndex < 0) {
        throw FormatException('Invalid base32 character in infohash: $input');
      }
      buffer = (buffer << 5) | charIndex;
      bitsLeft += 5;
      if (bitsLeft >= 8) {
        bitsLeft -= 8;
        output.add((buffer >> bitsLeft) & 0xFF);
      }
    }
    return output;
  }

  static String _stableHexHash(String input) {
    final bytes = utf8.encode(input);
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    var h3 = 0x85ebca6b;
    var h4 = 0xc2b2ae35;
    var h5 = 0x27d4eb2f;

    for (final b in bytes) {
      h1 = ((h1 ^ b) * 0x01000193) & 0xFFFFFFFF;
      h2 = ((h2 + b) * 0x85ebca6b) & 0xFFFFFFFF;
      h3 = ((h3 ^ (b << 3)) * 0xc2b2ae35) & 0xFFFFFFFF;
      h4 = ((h4 + (b << 5)) * 0x27d4eb2f) & 0xFFFFFFFF;
      h5 = ((h5 ^ (b << 7)) * 0x165667b1) & 0xFFFFFFFF;
    }

    return <int>[h1, h2, h3, h4, h5]
        .map((v) => v.toRadixString(16).padLeft(8, '0'))
        .join();
  }
}
