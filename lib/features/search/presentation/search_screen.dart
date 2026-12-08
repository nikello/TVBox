import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tvbox_player/data/local/app_settings_repository.dart';
import 'package:tvbox_player/data/tracker/tracker_repository.dart';
import 'package:tvbox_player/domain/tracker/tracker_provider.dart';
import 'package:tvbox_player/features/details/presentation/media_group_card.dart';
import 'package:tvbox_player/l10n/app_localizations.dart';

typedef _SearchRequest = ({String query, bool allTrackers});

final _searchProvider = FutureProvider.autoDispose
    .family<List<MediaGroup>, _SearchRequest>((ref, request) async {
      final trackers = request.allTrackers
          ? ref.watch(enabledTrackersProvider)
          : [?ref.watch(activeTrackerProvider)];
      final result = await ref
          .watch(trackerRepositoryProvider)
          .multiSearch(query: request.query, trackers: trackers);
      return result.groups;
    });

final _searchHistoryProvider = FutureProvider.autoDispose<List<String>>(
  (ref) => ref.watch(appDatabaseProvider).getRecentSearchQueries(limit: 8),
);

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _queryController = TextEditingController();
  String _submittedQuery = '';
  bool _searchAllTrackers = false;
  TorrentSortMode _sort = TorrentSortMode.seeders;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _submit(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return;
    if (ref.read(enabledTrackersProvider).isEmpty) return;
    final request = (query: normalized, allTrackers: _searchAllTrackers);
    if (_submittedQuery == normalized) {
      ref.invalidate(_searchProvider(request));
    }
    setState(() => _submittedQuery = normalized);

    try {
      await ref
          .read(appDatabaseProvider)
          .addSearchQuery(
            normalized,
            trackerId: _searchAllTrackers
                ? null
                : ref.read(activeTrackerIdProvider),
          );
      if (mounted) ref.invalidate(_searchHistoryProvider);
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.searchHistorySaveError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final trackers = ref.watch(trackersProvider);
    final hasTrackers = ref.watch(enabledTrackersProvider).isNotEmpty;
    final request = (query: _submittedQuery, allTrackers: _searchAllTrackers);
    final showResults = _submittedQuery.isNotEmpty && hasTrackers;
    final results = showResults ? ref.watch(_searchProvider(request)) : null;
    final history = ref.watch(_searchHistoryProvider).value ?? const <String>[];
    final groups = results == null || results.isLoading || results.hasError
        ? const <MediaGroup>[]
        : _sortedGroups(results.requireValue);

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: groups.length + 1,
      itemBuilder: (context, index) {
        if (index > 0) {
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: MediaGroupCard(group: groups[index - 1]),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.searchTitle, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 16),
            TextField(
              controller: _queryController,
              textInputAction: TextInputAction.search,
              onSubmitted: _submit,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                suffixIcon: IconButton(
                  onPressed: hasTrackers
                      ? () => _submit(_queryController.text)
                      : null,
                  tooltip: l10n.searchTitle,
                  icon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.searchScopeCurrent),
                  selected: !_searchAllTrackers,
                  onSelected: (_) => setState(() => _searchAllTrackers = false),
                ),
                ChoiceChip(
                  label: Text(l10n.searchScopeAll),
                  selected: _searchAllTrackers,
                  onSelected: (_) => setState(() => _searchAllTrackers = true),
                ),
              ],
            ),
            if (history.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(l10n.searchRecent, style: theme.textTheme.titleSmall),
              Wrap(
                spacing: 8,
                children: [
                  for (final query in history)
                    ActionChip(
                      label: Text(
                        query,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onPressed: hasTrackers
                          ? () async {
                              _queryController.text = query;
                              await _submit(query);
                            }
                          : null,
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            if (trackers.isLoading && !hasTrackers)
              const LinearProgressIndicator()
            else if (trackers.hasError)
              _error(l10n, () => ref.invalidate(trackersProvider))
            else if (!hasTrackers)
              Text(l10n.catalogNoTrackerSelected)
            else if (results == null)
              Text(l10n.searchEmptyPrompt)
            else if (results.isLoading)
              const LinearProgressIndicator()
            else if (results.hasError)
              _error(l10n, () => ref.invalidate(_searchProvider(request)))
            else if (groups.isEmpty)
              Text(l10n.trackerNoResults)
            else
              DropdownButton<TorrentSortMode>(
                value: _sort,
                onChanged: (sort) {
                  if (sort != null) setState(() => _sort = sort);
                },
                items: [
                  for (final sort in TorrentSortMode.values)
                    DropdownMenuItem(
                      value: sort,
                      child: Text(switch (sort) {
                        TorrentSortMode.seeders => l10n.searchSortSeeders,
                        TorrentSortMode.size => l10n.searchSortSize,
                        TorrentSortMode.date => l10n.searchSortDate,
                        TorrentSortMode.quality => l10n.searchSortQuality,
                      }),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _error(AppLocalizations l10n, VoidCallback retry) => ListTile(
    title: Text(l10n.trackerLoadError),
    trailing: TextButton(onPressed: retry, child: Text(l10n.retryAction)),
  );

  List<MediaGroup> _sortedGroups(List<MediaGroup> groups) {
    if (_sort == TorrentSortMode.seeders || groups.isEmpty) return groups;
    final releases = TrackerRepository.sortTorrents(
      groups.expand((group) => group.torrents).toList(),
      _sort,
    );
    final rank = {
      for (final (index, torrent) in releases.indexed) torrent: index,
    };
    final sorted = [
      for (final group in groups)
        MediaGroup(
          media: group.media,
          torrents: TrackerRepository.sortTorrents(group.torrents, _sort),
        ),
    ];
    sorted.sort(
      (a, b) => rank[a.torrents.first]!.compareTo(rank[b.torrents.first]!),
    );
    return sorted;
  }
}
