import 'dart:collection';
import 'dart:io';
import 'dart:typed_data';

/// Bounded LRU / ring-buffer cache for streamed torrent byte chunks.
///
/// Keeps memory and flash usage strictly under [maxBytes] (ideal for low-storage
/// Android TV boxes). Supports optional disk persistence under [cacheDirectory].
class RingBufferCache {
  RingBufferCache({required int maxBytes, Directory? cacheDirectory})
    : _maxBytes = maxBytes < 0 ? 0 : maxBytes {
    _cacheDirectory = cacheDirectory;
  }

  int _maxBytes;
  Directory? _cacheDirectory;
  final LinkedHashMap<String, _CacheEntry> _entries =
      LinkedHashMap<String, _CacheEntry>();
  int _usedBytes = 0;
  int _evictionsCount = 0;

  int get maxBytes => _maxBytes;
  int get usedBytes => _usedBytes;
  int get entryCount => _entries.length;
  int get evictionsCount => _evictionsCount;

  /// Updates the cache capacity limit and evicts oldest entries if needed.
  Future<void> updateMaxBytes(int maxBytes) async {
    _maxBytes = maxBytes < 0 ? 0 : maxBytes;
    await _evictToFit(0);
  }

  /// Updates the disk directory used for cached chunks.
  void updateCacheDirectory(Directory? directory) {
    _cacheDirectory = directory;
  }

  /// Stores [bytes] under [key], evicting least-recently-used entries if adding
  /// the chunk would exceed [maxBytes].
  Future<bool> put(String key, Uint8List bytes) async {
    if (_maxBytes == 0 || bytes.length > _maxBytes) {
      return false;
    }

    if (_entries.containsKey(key)) {
      await remove(key);
    }

    await _evictToFit(bytes.length);

    File? backingFile;
    if (_cacheDirectory != null) {
      if (!await _cacheDirectory!.exists()) {
        await _cacheDirectory!.create(recursive: true);
      }
      final safeName = key.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      backingFile = File('${_cacheDirectory!.path}/$safeName.chunk');
      await backingFile.writeAsBytes(bytes);
    }

    _entries[key] = _CacheEntry(
      bytes: backingFile == null ? bytes : null,
      file: backingFile,
      sizeBytes: bytes.length,
    );
    _usedBytes += bytes.length;
    return true;
  }

  /// Retrieves cached bytes for [key] and marks the entry as most-recently-used.
  Future<Uint8List?> get(String key) async {
    final entry = _entries.remove(key);
    if (entry == null) return null;

    if (entry.file != null) {
      if (!await entry.file!.exists()) {
        _usedBytes -= entry.sizeBytes;
        return null;
      }
      final data = await entry.file!.readAsBytes();
      _entries[key] = entry;
      return data;
    }

    _entries[key] = entry;
    return entry.bytes;
  }

  bool containsKey(String key) => _entries.containsKey(key);

  /// Removes a single entry by [key].
  Future<void> remove(String key) async {
    final existing = _entries.remove(key);
    if (existing == null) return;
    _usedBytes -= existing.sizeBytes;
    await _deleteEntryFile(existing);
  }

  /// Removes all cached entries whose key starts with `'<prefix>:'`.
  Future<void> removeByPrefix(String prefix) async {
    final keysToRemove = _entries.keys
        .where((key) => key.startsWith('$prefix:'))
        .toList(growable: false);
    for (final key in keysToRemove) {
      await remove(key);
    }
  }

  /// Purges all cached entries and deletes any temporary chunk files.
  Future<void> clear() async {
    final entries = _entries.values.toList(growable: false);
    _entries.clear();
    _usedBytes = 0;
    for (final entry in entries) {
      await _deleteEntryFile(entry);
    }
  }

  Future<void> _evictToFit(int incomingBytes) async {
    while (_entries.isNotEmpty && _usedBytes + incomingBytes > _maxBytes) {
      final oldestKey = _entries.keys.first;
      final removed = _entries.remove(oldestKey);
      if (removed != null) {
        _usedBytes -= removed.sizeBytes;
        _evictionsCount++;
        await _deleteEntryFile(removed);
      }
    }
  }

  Future<void> _deleteEntryFile(_CacheEntry entry) async {
    final file = entry.file;
    if (file != null && await file.exists()) {
      await file.delete();
    }
  }
}

class _CacheEntry {
  const _CacheEntry({
    required this.bytes,
    required this.file,
    required this.sizeBytes,
  });

  final Uint8List? bytes;
  final File? file;
  final int sizeBytes;
}
