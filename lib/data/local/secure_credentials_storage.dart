import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secret credentials for a private or API-key-protected tracker.
@immutable
class TrackerCredentials {
  const TrackerCredentials({
    this.apiKey,
    this.username,
    this.password,
    this.cookie,
  });

  factory TrackerCredentials.fromJson(Map<String, dynamic> json) {
    return TrackerCredentials(
      apiKey: json['apiKey'] as String?,
      username: json['username'] as String?,
      password: json['password'] as String?,
      cookie: json['cookie'] as String?,
    );
  }

  final String? apiKey;
  final String? username;
  final String? password;
  final String? cookie;

  bool get isEmpty =>
      (apiKey == null || apiKey!.isEmpty) &&
      (username == null || username!.isEmpty) &&
      (password == null || password!.isEmpty) &&
      (cookie == null || cookie!.isEmpty);

  Map<String, dynamic> toJson() => <String, dynamic>{
    if (apiKey != null) 'apiKey': apiKey,
    if (username != null) 'username': username,
    if (password != null) 'password': password,
    if (cookie != null) 'cookie': cookie,
  };
}

/// Encrypted credential storage backed by [FlutterSecureStorage].
class SecureCredentialsStorage {
  SecureCredentialsStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  final Map<String, String> _memoryFallback = <String, String>{};

  static String _keyForTracker(String trackerId) => 'tracker_creds_$trackerId';

  Future<void> saveTrackerCredentials(
    String trackerId,
    TrackerCredentials credentials,
  ) async {
    if (credentials.isEmpty) {
      await deleteTrackerCredentials(trackerId);
      return;
    }
    final encoded = jsonEncode(credentials.toJson());
    try {
      await _storage.write(key: _keyForTracker(trackerId), value: encoded);
    } on MissingPluginException {
      _memoryFallback[_keyForTracker(trackerId)] = encoded;
    }
  }

  Future<TrackerCredentials?> readTrackerCredentials(String trackerId) async {
    String? raw;
    try {
      raw = await _storage.read(key: _keyForTracker(trackerId));
    } on MissingPluginException {
      raw = _memoryFallback[_keyForTracker(trackerId)];
    }
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return TrackerCredentials.fromJson(decoded);
  }

  Future<void> deleteTrackerCredentials(String trackerId) async {
    _memoryFallback.remove(_keyForTracker(trackerId));
    try {
      await _storage.delete(key: _keyForTracker(trackerId));
    } on MissingPluginException {
      // Nothing to delete on headless test VM without platform plugin.
    }
  }
}
