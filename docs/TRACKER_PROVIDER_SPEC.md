# Спецификация провайдеров трекеров

Система трекеров спроектирована так, чтобы пользователь мог как выбирать готовые трекеры «из коробки», так и подключать собственные источники без пересборки приложения.

---

## 1. Типы источников

1. **Встроенные пресеты (`preset`):**
   - Предустановленные конфигурации публичных/открытых каталогов с возможностью редактировать зеркало.
2. **Torznab / Jackett / Prowlarr (`torznab`):**
   - Универсальный стандарт API для индексаторов торрентов.
   - Пользователь указывает `Base URL` (например, `http://192.168.1.10:9117/api/v2.0/indexers/all/results/torznab/`) и `API Key`.
   - Позволяет в один клик подключить десятки любых трекеров через домашний Jackett или Prowlarr.
3. **Пользовательский декларативный трекер (`custom_web` / `custom_json`):**
   - Конфигурация в формате JSON, описывающая URL поиска и правила извлечения полей (CSS-селекторы / XPath / JSONPath).
   - Удобно для добавления локальных или нишевых трекеров, а также обмена конфигами с сообществом.

---

## 2. Модель конфигурации трекера (`TrackerConfig`)

Пример JSON-конфигурации пользовательского трекера:

```json
{
  "id": "custom_example_tracker",
  "name": "Example Tracker",
  "type": "torznab",
  "enabled": true,
  "baseUrl": "https://tracker.example.org",
  "mirrors": [
    "https://mirror1.example.org",
    "https://mirror2.example.org"
  ],
  "language": "ru",
  "categories": ["movies", "series", "anime"],
  "auth": {
    "mode": "api_key",
    "requiresCredentials": true
  },
  "rateLimitMs": 500,
  "timeoutMs": 10000
}
```

Для `custom_web` дополнительно задаётся блок `selectors`:

```json
{
  "searchUrlTemplate": "{baseUrl}/search?q={query}&page={page}",
  "selectors": {
    "row": "table.torrents tbody tr",
    "title": "td.title a",
    "detailsUrl": "td.title a@href",
    "magnet": "a.magnet@href",
    "torrentUrl": "a.dl@href",
    "sizeText": "td.size",
    "seeders": "td.seeds",
    "leechers": "td.leech",
    "date": "td.date"
  }
}
```

---

## 3. Единый интерфейс `TrackerProvider`

Каждый провайдер реализует следующий контракт:

| Метод | Назначение | Возвращает |
| :--- | :--- | :--- |
| `getCatalog(CatalogFilter)` | Получение лент (популярное, новинки, фильтры по категории) | `List<TorrentItem>` / `List<MediaItem>` |
| `search(SearchQuery)` | Поиск по текстовому запросу, категории, странице | `SearchResult` (список + пагинация) |
| `resolveTorrent(TorrentItem)` | Получение magnet-ссылки или `.torrent` байтов со страницы раздачи (если нет в списке поиска) | `TorrentSource` |
| `healthCheck()` | Проверка доступности основного URL и зеркал, измерение задержки | `TrackerStatus` (`online`, `authError`, `unreachable`, `latencyMs`) |

---

## 4. Парсинг и нормализация метаданных раздачи

Чтобы UI красиво отображал карточки и бейджи независимо от трекера, сырой заголовок раздачи (например, `Interstellar.2014.UHD.BDRemux.2160p.HDR.HEVC.Dub.mkv`) проходит через нормализатор:
- **Разрешение:** `2160p (4K)`, `1080p`, `720p`, `480p`
- **Видеоформат:** `HEVC/x265`, `AVC/x264`, `AV1`, `HDR10`, `Dolby Vision`
- **Источник (Rip):** `BDRemux`, `WEB-DL`, `BDRip`, `WEBRip`
- **Аудио / Озвучка:** `Dub`, `MVO`, `AVO`, `Original`, `Sub`
- **Размер:** конвертация строк (`14.5 GB`, `1,4 ГБ`) в `sizeBytes` для точной сортировки

---

## 5. Жизненный цикл пользовательского трекера

1. **Добавление:** пользователь выбирает тип трекера (или сканирует QR-код для ввода с телефона), вводит параметры.
2. **Валидация (`Test Connection`):** приложение выполняет `healthCheck()` и пробный запрос, показывая сколько результатов найдено.
3. **Сохранение:** метаданные сохраняются в локальную БД (`Drift`), а секреты (`apiKey`, `cookie`, `password`) — в `FlutterSecureStorage`.
4. **Использование:** трекер мгновенно появляется в быстром переключателе на главном экране и в фильтрах поиска.
5. **Резервное переключение:** при сбое основного домена автоматически проверяется список `mirrors`.
