import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tvbox_player/data/local/app_settings_repository.dart';
import 'package:tvbox_player/data/tracker/tracker_repository.dart';
import 'package:tvbox_player/domain/models/tracker_config.dart';
import 'package:tvbox_player/domain/tracker/tracker_provider.dart';
import 'package:tvbox_player/features/details/presentation/media_group_card.dart';
import 'package:tvbox_player/l10n/app_localizations.dart';

final _catalogProvider = FutureProvider.autoDispose
    .family<List<MediaGroup>, CatalogSection>((ref, section) async {
      final tracker = ref.watch(activeTrackerProvider);
      if (tracker == null) return const [];
      return ref
          .watch(trackerRepositoryProvider)
          .fetchCatalog(
            trackers: [tracker],
            filter: CatalogFilter(section: section),
          );
    });

class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final trackers = ref.watch(trackersProvider);
    final enabled = ref.watch(enabledTrackersProvider);
    final active = ref.watch(activeTrackerProvider);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          l10n.catalogTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        if (enabled.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: MenuAnchor(
              menuChildren: [
                for (final tracker in enabled)
                  MenuItemButton(
                    leadingIcon: Icon(
                      tracker.id == active?.id
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                    ),
                    onPressed: () => _selectTracker(context, ref, tracker),
                    child: Text(tracker.name),
                  ),
              ],
              builder: (context, controller, _) => OutlinedButton.icon(
                autofocus: true,
                onPressed: () =>
                    controller.isOpen ? controller.close() : controller.open(),
                icon: const Icon(Icons.dns_outlined),
                label: Text(
                  '${l10n.catalogActiveTracker}: ${active?.name ?? ''}',
                ),
              ),
            ),
          ),
        if (trackers.isLoading && active == null)
          const LinearProgressIndicator()
        else if (trackers.hasError)
          ListTile(
            title: Text(l10n.trackerLoadError),
            trailing: TextButton(
              onPressed: () => ref.invalidate(trackersProvider),
              child: Text(l10n.retryAction),
            ),
          )
        else if (active == null)
          Text(l10n.catalogNoTrackerSelected)
        else
          for (final section in CatalogSection.values)
            _CatalogShelf(section: section),
      ],
    );
  }

  Future<void> _selectTracker(
    BuildContext context,
    WidgetRef ref,
    TrackerConfig tracker,
  ) async {
    try {
      await ref
          .read(appSettingsProvider.notifier)
          .updateSettings(
            (settings) => settings.copyWith(activeTrackerIds: [tracker.id]),
          );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).settingsSaveError)),
      );
    }
  }
}

class _CatalogShelf extends ConsumerWidget {
  const _CatalogShelf({required this.section});

  final CatalogSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(_catalogProvider(section));
    final title = switch (section) {
      CatalogSection.popular => l10n.catalogPopular,
      CatalogSection.latest => l10n.catalogLatest,
      CatalogSection.movies => l10n.catalogMovies,
      CatalogSection.series => l10n.catalogSeries,
    };

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          data.when(
            skipLoadingOnReload: false,
            data: (groups) => groups.isEmpty
                ? Text(l10n.trackerNoResults)
                : SizedBox(
                    height: 220,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(4),
                      scrollDirection: Axis.horizontal,
                      itemCount: groups.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (_, index) => SizedBox(
                        width: 160,
                        child: MediaGroupCard(
                          group: groups[index],
                          showPoster: true,
                        ),
                      ),
                    ),
                  ),
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => ListTile(
              title: Text(l10n.trackerLoadError),
              trailing: TextButton(
                onPressed: () => ref.invalidate(_catalogProvider(section)),
                child: Text(l10n.retryAction),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
