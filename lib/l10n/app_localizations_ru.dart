// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'TVBox Player';

  @override
  String get navCatalog => 'Каталог';

  @override
  String get navSearch => 'Поиск';

  @override
  String get navLibrary => 'Библиотека';

  @override
  String get navSettings => 'Настройки';

  @override
  String get catalogTitle => 'Каталог';

  @override
  String get catalogSubtitle =>
      'Выберите трекер или откройте популярные раздачи';

  @override
  String get catalogContinueWatching => 'Продолжить просмотр';

  @override
  String get catalogPopular => 'Популярные раздачи';

  @override
  String get catalogActiveTracker => 'Активный трекер';

  @override
  String get catalogNoTrackerSelected => 'Трекер не выбран';

  @override
  String get searchTitle => 'Поиск';

  @override
  String get searchHint => 'Поиск фильмов, сериалов, раздач...';

  @override
  String get searchScopeCurrent => 'Текущий трекер';

  @override
  String get searchScopeAll => 'Все включённые трекеры';

  @override
  String get searchEmptyPrompt =>
      'Введите название для поиска по подключённым трекерам.';

  @override
  String get libraryTitle => 'Библиотека';

  @override
  String get libraryFavorites => 'Избранное';

  @override
  String get libraryHistory => 'История просмотров';

  @override
  String get libraryEmpty =>
      'Здесь появятся избранные фильмы и история просмотров.';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsCategoryTrackers => 'Трекеры';

  @override
  String get settingsCategoryNetwork => 'Сеть и торрент';

  @override
  String get settingsCategoryCache => 'Кэш и память';

  @override
  String get settingsCategoryPlayer => 'Видеоплеер';

  @override
  String get settingsCategoryInterface => 'Интерфейс и язык';

  @override
  String get settingsCategoryDiagnostics => 'Диагностика и о приложении';

  @override
  String get settingsLanguage => 'Язык приложения';

  @override
  String get settingsLanguageSystem => 'Системный';

  @override
  String get settingsLanguageRu => 'Русский';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsUiMode => 'Режим раскладки';

  @override
  String get settingsUiModeAuto => 'Авто';

  @override
  String get settingsUiModeTv => 'TV / Пульт';

  @override
  String get settingsUiModeMobile => 'Смартфон / Десктоп';

  @override
  String get settingsEngineMode => 'Торрент-движок';

  @override
  String get settingsEngineEmbedded => 'Встроенный движок';

  @override
  String get settingsEngineTorrServer => 'Внешний TorrServer';

  @override
  String get settingsTorrServerUrl => 'Адрес TorrServer';

  @override
  String get settingsDownloadLimit => 'Лимит скорости загрузки';

  @override
  String get settingsUploadLimit => 'Лимит скорости отдачи';

  @override
  String get settingsUnlimited => 'Без ограничений';

  @override
  String get settingsMaxConnections => 'Лимит пиров / соединений';

  @override
  String get settingsCacheLimit => 'Максимальный размер кэша';

  @override
  String get settingsAutoClearCache => 'Очищать кэш после закрытия плеера';

  @override
  String get settingsHwDecoding => 'Аппаратное декодирование видео';

  @override
  String get settingsDefaultAudioLang => 'Предпочитаемый язык аудио';

  @override
  String get settingsDefaultSubLang => 'Субтитры по умолчанию';

  @override
  String get settingsSubtitleOff => 'Выкл';

  @override
  String get settingsAppVersion => 'Версия';

  @override
  String speedKbps(int value) {
    return '$value КБ/с';
  }

  @override
  String speedMbps(int value) {
    return '$value Мбит/с';
  }

  @override
  String sizeMb(int value) {
    return '$value МБ';
  }

  @override
  String get statusComingSoon =>
      'Модуль инициализирован — реализация запланирована на следующем этапе.';

  @override
  String get catalogLatest => 'Новинки';

  @override
  String get catalogMovies => 'Фильмы';

  @override
  String get catalogSeries => 'Сериалы';

  @override
  String get trackerNoResults => 'Раздачи не найдены.';

  @override
  String get trackerLoadError => 'Не удалось загрузить данные трекеров.';

  @override
  String get retryAction => 'Повторить';

  @override
  String get settingsSaveError => 'Не удалось сохранить настройки.';

  @override
  String get searchRecent => 'Недавние запросы';

  @override
  String get searchHistorySaveError => 'Не удалось сохранить запрос в истории.';

  @override
  String get searchSortSeeders => 'По числу сидов';

  @override
  String get searchSortSize => 'По размеру';

  @override
  String get searchSortDate => 'По дате';

  @override
  String get searchSortQuality => 'По качеству';

  @override
  String get detailsReleases => 'Раздачи';

  @override
  String detailsSize(String size) {
    return '$size МиБ';
  }

  @override
  String detailsSeeders(String count) {
    return 'Сиды: $count';
  }

  @override
  String get trackerAddTorznab => 'Добавить Torznab-трекер';

  @override
  String get trackerEditTorznab => 'Изменить Torznab-трекер';

  @override
  String get trackerName => 'Название трекера';

  @override
  String get trackerEndpoint => 'URL эндпоинта Torznab';

  @override
  String get trackerMirrors => 'URL зеркал (по одному на строку)';

  @override
  String get trackerApiKey => 'Ключ API';

  @override
  String get trackerKeepApiKey =>
      'При добавлении нового URL введите ключ заново';

  @override
  String get trackerRequiredField => 'Введите название.';

  @override
  String get trackerInvalidEndpoint =>
      'Введите URL с HTTP или HTTPS. Для ключа API используйте отдельное поле.';

  @override
  String get saveAction => 'Сохранить';

  @override
  String get playbackChooseFile => 'Выберите видеофайл';

  @override
  String get playbackPreparing => 'Подготовка потока';

  @override
  String get playbackNoVideoFiles => 'В этой раздаче нет видеофайлов.';

  @override
  String get playbackStartError =>
      'Не удалось подготовить раздачу. Проверьте источник и настройки движка.';

  @override
  String get playbackPlayerError => 'Плеер не смог открыть видео.';

  @override
  String get playbackStopError => 'Не удалось завершить очистку потока.';

  @override
  String get settingsInvalidTorrServerUrl =>
      'Введите адрес сервера по HTTP или HTTPS.';

  @override
  String get settingsTestTorrServer => 'Проверить подключение к TorrServer';

  @override
  String get settingsTorrServerReachable => 'TorrServer доступен.';

  @override
  String get settingsTorrServerUnreachable =>
      'Не удалось подключиться к TorrServer.';
}
