import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tvbox_player/data/local/app_database.dart';
import 'package:tvbox_player/domain/models/app_settings.dart';

/// Provides the singleton [AppDatabase] instance.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Reactive controller managing [AppSettings] with local Drift persistence.
class AppSettingsController extends AsyncNotifier<AppSettings> {
  Future<void> _pendingWrite = Future<void>.value();

  @override
  Future<AppSettings> build() async {
    final db = ref.watch(appDatabaseProvider);
    return db.loadSettings();
  }

  Future<void> updateSettings(
    AppSettings Function(AppSettings current) transform,
  ) {
    final write = _pendingWrite.then((_) async {
      final current = state.value ?? await future;
      final updated = transform(current);
      await ref.read(appDatabaseProvider).saveSettings(updated);
      if (ref.mounted) state = AsyncData(updated);
    });
    _pendingWrite = write.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return write;
  }

  Future<void> setLanguageCode(String languageCode) {
    return updateSettings(
      (current) => current.copyWith(languageCode: languageCode),
    );
  }

  Future<void> setUiMode(UiLayoutMode mode) {
    return updateSettings((current) => current.copyWith(uiMode: mode));
  }

  Future<void> setEngineMode(TorrentEngineMode mode) {
    return updateSettings((current) => current.copyWith(engineMode: mode));
  }

  Future<void> setTorrServerUrl(String url) {
    return updateSettings((current) => current.copyWith(torrServerUrl: url));
  }

  Future<void> setDownloadLimitKbps(int kbps) {
    return updateSettings(
      (current) => current.copyWith(downloadLimitKbps: kbps),
    );
  }

  Future<void> setUploadLimitKbps(int kbps) {
    return updateSettings((current) => current.copyWith(uploadLimitKbps: kbps));
  }

  Future<void> setHwDecoding(bool enabled) {
    return updateSettings((current) => current.copyWith(hwDecoding: enabled));
  }

  Future<void> setAutoClearCache(bool enabled) {
    return updateSettings(
      (current) => current.copyWith(autoClearCache: enabled),
    );
  }
}

/// Global provider for reading and mutating [AppSettings].
final appSettingsProvider =
    AsyncNotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );

/// Derives the active [Locale] from [AppSettings.languageCode] (`null` = system).
final appLocaleProvider = Provider<Locale?>((ref) {
  final settings = ref.watch(appSettingsProvider).value;
  final code = settings?.languageCode ?? 'system';
  if (code == 'system' || code.isEmpty) return null;
  return Locale(code);
});
