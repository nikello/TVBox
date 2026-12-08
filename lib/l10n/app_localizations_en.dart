// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TVBox Player';

  @override
  String get navCatalog => 'Catalog';

  @override
  String get navSearch => 'Search';

  @override
  String get navLibrary => 'Library';

  @override
  String get navSettings => 'Settings';

  @override
  String get catalogTitle => 'Catalog';

  @override
  String get catalogSubtitle => 'Select a tracker or browse trending releases';

  @override
  String get catalogContinueWatching => 'Continue watching';

  @override
  String get catalogPopular => 'Popular releases';

  @override
  String get catalogActiveTracker => 'Active tracker';

  @override
  String get catalogNoTrackerSelected => 'No tracker selected';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search movies, series, torrents...';

  @override
  String get searchScopeCurrent => 'Current tracker';

  @override
  String get searchScopeAll => 'All enabled trackers';

  @override
  String get searchEmptyPrompt =>
      'Enter a title to search across configured trackers.';

  @override
  String get libraryTitle => 'Library';

  @override
  String get libraryFavorites => 'Favorites';

  @override
  String get libraryHistory => 'Watch history';

  @override
  String get libraryEmpty =>
      'Your favorites and watch history will appear here.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsCategoryTrackers => 'Trackers';

  @override
  String get settingsCategoryNetwork => 'Network & Torrent';

  @override
  String get settingsCategoryCache => 'Cache & Memory';

  @override
  String get settingsCategoryPlayer => 'Video Player';

  @override
  String get settingsCategoryInterface => 'Interface & Language';

  @override
  String get settingsCategoryDiagnostics => 'Diagnostics & About';

  @override
  String get settingsLanguage => 'Application language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsLanguageRu => 'Русский';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsUiMode => 'Layout mode';

  @override
  String get settingsUiModeAuto => 'Auto';

  @override
  String get settingsUiModeTv => 'TV / D-pad';

  @override
  String get settingsUiModeMobile => 'Mobile / Desktop';

  @override
  String get settingsEngineMode => 'Torrent engine';

  @override
  String get settingsEngineEmbedded => 'Built-in engine';

  @override
  String get settingsEngineTorrServer => 'External TorrServer';

  @override
  String get settingsTorrServerUrl => 'TorrServer URL';

  @override
  String get settingsDownloadLimit => 'Download speed limit';

  @override
  String get settingsUploadLimit => 'Upload speed limit';

  @override
  String get settingsUnlimited => 'Unlimited';

  @override
  String get settingsMaxConnections => 'Max peer connections';

  @override
  String get settingsCacheLimit => 'Max cache size';

  @override
  String get settingsAutoClearCache => 'Clear cache after closing player';

  @override
  String get settingsHwDecoding => 'Hardware video decoding';

  @override
  String get settingsDefaultAudioLang => 'Preferred audio language';

  @override
  String get settingsDefaultSubLang => 'Preferred subtitle language';

  @override
  String get settingsSubtitleOff => 'Off';

  @override
  String get settingsAppVersion => 'Version';

  @override
  String speedKbps(int value) {
    return '$value KB/s';
  }

  @override
  String speedMbps(int value) {
    return '$value Mbps';
  }

  @override
  String sizeMb(int value) {
    return '$value MB';
  }

  @override
  String get statusComingSoon =>
      'Module initialized — implementation coming in next milestone.';

  @override
  String get catalogLatest => 'Latest releases';

  @override
  String get catalogMovies => 'Movies';

  @override
  String get catalogSeries => 'Series';

  @override
  String get trackerNoResults => 'No releases found.';

  @override
  String get trackerLoadError => 'Could not load data from the trackers.';

  @override
  String get retryAction => 'Retry';

  @override
  String get settingsSaveError => 'Could not save settings.';

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchHistorySaveError => 'Could not save the query to history.';

  @override
  String get searchSortSeeders => 'By seeders';

  @override
  String get searchSortSize => 'By size';

  @override
  String get searchSortDate => 'By date';

  @override
  String get searchSortQuality => 'By quality';

  @override
  String get detailsReleases => 'Releases';

  @override
  String detailsSize(String size) {
    return '$size MiB';
  }

  @override
  String detailsSeeders(String count) {
    return 'Seeders: $count';
  }

  @override
  String get trackerAddTorznab => 'Add Torznab tracker';

  @override
  String get trackerEditTorznab => 'Edit Torznab tracker';

  @override
  String get trackerName => 'Tracker name';

  @override
  String get trackerEndpoint => 'Torznab endpoint URL';

  @override
  String get trackerMirrors => 'Mirror URLs (one per line)';

  @override
  String get trackerApiKey => 'API key';

  @override
  String get trackerKeepApiKey => 'Enter the key again if adding a new URL';

  @override
  String get trackerRequiredField => 'Enter a name.';

  @override
  String get trackerInvalidEndpoint =>
      'Enter an HTTP or HTTPS URL with the API key in its own field.';

  @override
  String get saveAction => 'Save';

  @override
  String get playbackChooseFile => 'Choose a video file';

  @override
  String get playbackPreparing => 'Preparing stream';

  @override
  String get playbackNoVideoFiles => 'This release has no video files.';

  @override
  String get playbackStartError =>
      'Could not prepare this release. Check the source and streaming engine settings.';

  @override
  String get playbackPlayerError => 'The player could not open this video.';

  @override
  String get playbackStopError => 'Could not finish cleaning up the stream.';

  @override
  String get settingsInvalidTorrServerUrl =>
      'Enter an HTTP or HTTPS server address.';

  @override
  String get settingsTestTorrServer => 'Test TorrServer connection';

  @override
  String get settingsTorrServerReachable => 'TorrServer is reachable.';

  @override
  String get settingsTorrServerUnreachable =>
      'Could not connect to TorrServer.';
}
