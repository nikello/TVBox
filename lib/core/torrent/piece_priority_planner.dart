import 'package:flutter/foundation.dart';

/// Download urgency assigned to a torrent piece during streaming.
enum PiecePriority { none, normal, high, critical }

/// Result of planning piece priorities around a playback byte offset.
@immutable
class PiecePriorityPlan {
  const PiecePriorityPlan({
    required this.totalPieces,
    required this.seekPieceIndex,
    required this.priorities,
  });

  final int totalPieces;
  final int seekPieceIndex;
  final Map<int, PiecePriority> priorities;

  PiecePriority priorityFor(int pieceIndex) =>
      priorities[pieceIndex] ?? PiecePriority.none;

  List<int> piecesWithPriority(PiecePriority target) {
    return priorities.entries
        .where((entry) => entry.value == target)
        .map((entry) => entry.key)
        .toList(growable: false)
      ..sort();
  }
}

/// Computes sequential and seek-aware piece priorities for video streaming.
///
/// Always prioritizes the beginning (~2%) and tail (~1%) of a file so container
/// headers (MKV Cues / MP4 `moov` atom) are fetched immediately, followed by a
/// high-priority playback window at the current seek offset and a readahead
/// buffer ahead of it.
abstract final class PiecePriorityPlanner {
  static const int defaultPieceLengthBytes = 1024 * 1024; // 1 MiB
  static const int defaultReadaheadBytes = 32 * 1024 * 1024; // 32 MiB

  static PiecePriorityPlan plan({
    required int fileSizeBytes,
    int pieceLengthBytes = defaultPieceLengthBytes,
    int seekOffsetBytes = 0,
    int readaheadBytes = defaultReadaheadBytes,
    double headerRatio = 0.02,
    double footerRatio = 0.01,
  }) {
    if (fileSizeBytes <= 0 || pieceLengthBytes <= 0) {
      return const PiecePriorityPlan(
        totalPieces: 0,
        seekPieceIndex: 0,
        priorities: <int, PiecePriority>{},
      );
    }

    final totalPieces = (fileSizeBytes + pieceLengthBytes - 1) ~/ pieceLengthBytes;
    final clampedOffset = seekOffsetBytes.clamp(0, fileSizeBytes - 1);
    final seekPieceIndex = clampedOffset ~/ pieceLengthBytes;

    final priorities = <int, PiecePriority>{};

    void upgrade(int index, PiecePriority next) {
      if (index < 0 || index >= totalPieces) return;
      final current = priorities[index] ?? PiecePriority.none;
      if (next.index > current.index) {
        priorities[index] = next;
      }
    }

    // 1. Critical container headers and seek index at start and end of file.
    final headerCount = (totalPieces * headerRatio).ceil().clamp(1, totalPieces);
    final minHeaderCount = totalPieces >= 2 ? headerCount.clamp(2, totalPieces) : 1;
    for (var i = 0; i < minHeaderCount; i++) {
      upgrade(i, PiecePriority.critical);
    }

    final footerCount = (totalPieces * footerRatio).ceil().clamp(1, totalPieces);
    for (var i = totalPieces - footerCount; i < totalPieces; i++) {
      upgrade(i, PiecePriority.critical);
    }

    // 2. Immediate playback window at seek offset.
    const immediateWindowPieces = 3;
    for (var i = 0; i < immediateWindowPieces; i++) {
      upgrade(seekPieceIndex + i, PiecePriority.high);
    }

    // 3. Readahead window ahead of seek position.
    final readaheadPieces = (readaheadBytes / pieceLengthBytes).ceil().clamp(1, totalPieces);
    final endReadahead = (seekPieceIndex + readaheadPieces).clamp(0, totalPieces);
    for (var i = seekPieceIndex + immediateWindowPieces; i < endReadahead; i++) {
      upgrade(i, PiecePriority.normal);
    }

    return PiecePriorityPlan(
      totalPieces: totalPieces,
      seekPieceIndex: seekPieceIndex,
      priorities: Map<int, PiecePriority>.unmodifiable(priorities),
    );
  }
}
