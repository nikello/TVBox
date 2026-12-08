import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TVBox Player'**
  String get appTitle;

  /// No description provided for @navCatalog.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get navCatalog;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @catalogTitle.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get catalogTitle;

  /// No description provided for @catalogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select a tracker or browse trending releases'**
  String get catalogSubtitle;

  /// No description provided for @catalogContinueWatching.
  ///
  /// In en, this message translates to:
  /// **'Continue watching'**
  String get catalogContinueWatching;

  /// No description provided for @catalogPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular releases'**
  String get catalogPopular;

  /// No description provided for @catalogActiveTracker.
  ///
  /// In en, this message translates to:
  /// **'Active tracker'**
  String get catalogActiveTracker;

  /// No description provided for @catalogNoTrackerSelected.
  ///
  /// In en, this message translates to:
  /// **'No tracker selected'**
  String get catalogNoTrackerSelected;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search movies, series, torrents...'**
  String get searchHint;

  /// No description provided for @searchScopeCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current tracker'**
  String get searchScopeCurrent;

  /// No description provided for @searchScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All enabled trackers'**
  String get searchScopeAll;

  /// No description provided for @searchEmptyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter a title to search across configured trackers.'**
  String get searchEmptyPrompt;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @libraryFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get libraryFavorites;

  /// No description provided for @libraryHistory.
  ///
  /// In en, this message translates to:
  /// **'Watch history'**
  String get libraryHistory;

  /// No description provided for @libraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your favorites and watch history will appear here.'**
  String get libraryEmpty;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsCategoryTrackers.
  ///
  /// In en, this message translates to:
  /// **'Trackers'**
  String get settingsCategoryTrackers;

  /// No description provided for @settingsCategoryNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network & Torrent'**
  String get settingsCategoryNetwork;

  /// No description provided for @settingsCategoryCache.
  ///
  /// In en, this message translates to:
  /// **'Cache & Memory'**
  String get settingsCategoryCache;

  /// No description provided for @settingsCategoryPlayer.
  ///
  /// In en, this message translates to:
  /// **'Video Player'**
  String get settingsCategoryPlayer;

  /// No description provided for @settingsCategoryInterface.
  ///
  /// In en, this message translates to:
  /// **'Interface & Language'**
  String get settingsCategoryInterface;

  /// No description provided for @settingsCategoryDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics & About'**
  String get settingsCategoryDiagnostics;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Application language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageRu.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get settingsLanguageRu;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsUiMode.
  ///
  /// In en, this message translates to:
  /// **'Layout mode'**
  String get settingsUiMode;

  /// No description provided for @settingsUiModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get settingsUiModeAuto;

  /// No description provided for @settingsUiModeTv.
  ///
  /// In en, this message translates to:
  /// **'TV / D-pad'**
  String get settingsUiModeTv;

  /// No description provided for @settingsUiModeMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile / Desktop'**
  String get settingsUiModeMobile;

  /// No description provided for @settingsEngineMode.
  ///
  /// In en, this message translates to:
  /// **'Torrent engine'**
  String get settingsEngineMode;

  /// No description provided for @settingsEngineEmbedded.
  ///
  /// In en, this message translates to:
  /// **'Built-in engine'**
  String get settingsEngineEmbedded;

  /// No description provided for @settingsEngineTorrServer.
  ///
  /// In en, this message translates to:
  /// **'External TorrServer'**
  String get settingsEngineTorrServer;

  /// No description provided for @settingsTorrServerUrl.
  ///
  /// In en, this message translates to:
  /// **'TorrServer URL'**
  String get settingsTorrServerUrl;

  /// No description provided for @settingsDownloadLimit.
  ///
  /// In en, this message translates to:
  /// **'Download speed limit'**
  String get settingsDownloadLimit;

  /// No description provided for @settingsUploadLimit.
  ///
  /// In en, this message translates to:
  /// **'Upload speed limit'**
  String get settingsUploadLimit;

  /// No description provided for @settingsUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get settingsUnlimited;

  /// No description provided for @settingsMaxConnections.
  ///
  /// In en, this message translates to:
  /// **'Max peer connections'**
  String get settingsMaxConnections;

  /// No description provided for @settingsCacheLimit.
  ///
  /// In en, this message translates to:
  /// **'Max cache size'**
  String get settingsCacheLimit;

  /// No description provided for @settingsAutoClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache after closing player'**
  String get settingsAutoClearCache;

  /// No description provided for @settingsHwDecoding.
  ///
  /// In en, this message translates to:
  /// **'Hardware video decoding'**
  String get settingsHwDecoding;

  /// No description provided for @settingsDefaultAudioLang.
  ///
  /// In en, this message translates to:
  /// **'Preferred audio language'**
  String get settingsDefaultAudioLang;

  /// No description provided for @settingsDefaultSubLang.
  ///
  /// In en, this message translates to:
  /// **'Preferred subtitle language'**
  String get settingsDefaultSubLang;

  /// No description provided for @settingsSubtitleOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsSubtitleOff;

  /// No description provided for @settingsAppVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsAppVersion;

  /// No description provided for @speedKbps.
  ///
  /// In en, this message translates to:
  /// **'{value} KB/s'**
  String speedKbps(int value);

  /// No description provided for @speedMbps.
  ///
  /// In en, this message translates to:
  /// **'{value} Mbps'**
  String speedMbps(int value);

  /// No description provided for @sizeMb.
  ///
  /// In en, this message translates to:
  /// **'{value} MB'**
  String sizeMb(int value);

  /// No description provided for @statusComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Module initialized — implementation coming in next milestone.'**
  String get statusComingSoon;

  /// No description provided for @catalogLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest releases'**
  String get catalogLatest;

  /// No description provided for @catalogMovies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get catalogMovies;

  /// No description provided for @catalogSeries.
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get catalogSeries;

  /// No description provided for @trackerNoResults.
  ///
  /// In en, this message translates to:
  /// **'No releases found.'**
  String get trackerNoResults;

  /// No description provided for @trackerLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load data from the trackers.'**
  String get trackerLoadError;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @settingsSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings.'**
  String get settingsSaveError;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchHistorySaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the query to history.'**
  String get searchHistorySaveError;

  /// No description provided for @searchSortSeeders.
  ///
  /// In en, this message translates to:
  /// **'By seeders'**
  String get searchSortSeeders;

  /// No description provided for @searchSortSize.
  ///
  /// In en, this message translates to:
  /// **'By size'**
  String get searchSortSize;

  /// No description provided for @searchSortDate.
  ///
  /// In en, this message translates to:
  /// **'By date'**
  String get searchSortDate;

  /// No description provided for @searchSortQuality.
  ///
  /// In en, this message translates to:
  /// **'By quality'**
  String get searchSortQuality;

  /// No description provided for @detailsReleases.
  ///
  /// In en, this message translates to:
  /// **'Releases'**
  String get detailsReleases;

  /// No description provided for @detailsSize.
  ///
  /// In en, this message translates to:
  /// **'{size} MiB'**
  String detailsSize(String size);

  /// No description provided for @detailsSeeders.
  ///
  /// In en, this message translates to:
  /// **'Seeders: {count}'**
  String detailsSeeders(String count);

  /// No description provided for @trackerAddTorznab.
  ///
  /// In en, this message translates to:
  /// **'Add Torznab tracker'**
  String get trackerAddTorznab;

  /// No description provided for @trackerEditTorznab.
  ///
  /// In en, this message translates to:
  /// **'Edit Torznab tracker'**
  String get trackerEditTorznab;

  /// No description provided for @trackerName.
  ///
  /// In en, this message translates to:
  /// **'Tracker name'**
  String get trackerName;

  /// No description provided for @trackerEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Torznab endpoint URL'**
  String get trackerEndpoint;

  /// No description provided for @trackerMirrors.
  ///
  /// In en, this message translates to:
  /// **'Mirror URLs (one per line)'**
  String get trackerMirrors;

  /// No description provided for @trackerApiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get trackerApiKey;

  /// No description provided for @trackerKeepApiKey.
  ///
  /// In en, this message translates to:
  /// **'Enter the key again if adding a new URL'**
  String get trackerKeepApiKey;

  /// No description provided for @trackerRequiredField.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get trackerRequiredField;

  /// No description provided for @trackerInvalidEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Enter an HTTP or HTTPS URL with the API key in its own field.'**
  String get trackerInvalidEndpoint;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @playbackChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a video file'**
  String get playbackChooseFile;

  /// No description provided for @playbackPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing stream'**
  String get playbackPreparing;

  /// No description provided for @playbackNoVideoFiles.
  ///
  /// In en, this message translates to:
  /// **'This release has no video files.'**
  String get playbackNoVideoFiles;

  /// No description provided for @playbackStartError.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare this release. Check the source and streaming engine settings.'**
  String get playbackStartError;

  /// No description provided for @playbackPlayerError.
  ///
  /// In en, this message translates to:
  /// **'The player could not open this video.'**
  String get playbackPlayerError;

  /// No description provided for @playbackStopError.
  ///
  /// In en, this message translates to:
  /// **'Could not finish cleaning up the stream.'**
  String get playbackStopError;

  /// No description provided for @settingsInvalidTorrServerUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter an HTTP or HTTPS server address.'**
  String get settingsInvalidTorrServerUrl;

  /// No description provided for @settingsTestTorrServer.
  ///
  /// In en, this message translates to:
  /// **'Test TorrServer connection'**
  String get settingsTestTorrServer;

  /// No description provided for @settingsTorrServerReachable.
  ///
  /// In en, this message translates to:
  /// **'TorrServer is reachable.'**
  String get settingsTorrServerReachable;

  /// No description provided for @settingsTorrServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to TorrServer.'**
  String get settingsTorrServerUnreachable;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
