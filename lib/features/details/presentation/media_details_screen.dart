import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tvbox_player/data/local/app_settings_repository.dart';
import 'package:tvbox_player/data/torrent/torrent_engine_provider.dart';
import 'package:tvbox_player/data/tracker/tracker_repository.dart';
import 'package:tvbox_player/domain/models/torrent_item.dart';
import 'package:tvbox_player/domain/torrent/torrent_engine.dart';
import 'package:tvbox_player/domain/tracker/tracker_provider.dart';
import 'package:tvbox_player/features/player/presentation/player_screen.dart';
import 'package:tvbox_player/l10n/app_localizations.dart';

class MediaDetailsScreen extends ConsumerStatefulWidget {
  const MediaDetailsScreen({super.key, required this.group});

  final MediaGroup group;

  @override
  ConsumerState<MediaDetailsScreen> createState() => _MediaDetailsScreenState();
}

class _MediaDetailsScreenState extends ConsumerState<MediaDetailsScreen> {
  TorrentItem? _openingRelease;

  Future<void> _playRelease(TorrentItem release) async {
    if (_openingRelease != null) return;
    setState(() => _openingRelease = release);

    TorrentEngine? engine;
    TorrentStreamSession? session;
    try {
      final settings = await ref.read(appSettingsProvider.future);
      if (!mounted) return;
      final repository = ref.read(trackerRepositoryProvider);
      final trackers = await repository.getTrackers();
      final source = await repository.resolveTorrent(release, trackers);
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

      final media = widget.group.media;
      engine = ref
          .read(torrentEngineProvider)
          .engineForSource(source.magnetOrUrl);
      session = await engine.startStream(
        source.magnetOrUrl,
        isTorrentFile: source.isTorrentFile,
        title: media.title,
        posterUrl: media.posterUrl,
      );
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

      final videos = session.files.where((file) => file.isVideo).toList();
      if (videos.isEmpty) {
        _showMessage(AppLocalizations.of(context).playbackNoVideoFiles);
        return;
      }

      final selected = videos.length == 1
          ? videos.single
          : await _chooseFile(videos);
      if (selected == null ||
          !mounted ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      if (selected.index != session.fileIndex) {
        session = await engine.startStream(
          source.magnetOrUrl,
          fileIndex: selected.index,
          isTorrentFile: source.isTorrentFile,
          title: media.title,
          posterUrl: media.posterUrl,
        );
      }
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (session.fileIndex != selected.index) {
        _showMessage(AppLocalizations.of(context).playbackStartError);
        return;
      }

      final streamUrl = session.streamUrl;
      final route = MaterialPageRoute<void>(
        builder: (_) => PlayerScreen(
          title: media.title,
          streamUrl: streamUrl,
          hardwareDecoding: settings.hwDecoding,
        ),
      );
      await Navigator.of(context, rootNavigator: true).push(route);
      await route.completed;
    } catch (_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        _showMessage(AppLocalizations.of(context).playbackStartError);
      }
    } finally {
      try {
        if (session != null) await engine!.stopStream(session.infoHash);
      } catch (_) {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          _showMessage(AppLocalizations.of(context).playbackStopError);
        }
      } finally {
        if (mounted) setState(() => _openingRelease = null);
      }
    }
  }

  Future<TorrentFileEntry?> _chooseFile(List<TorrentFileEntry> files) {
    return showDialog<TorrentFileEntry>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppLocalizations.of(context).playbackChooseFile),
        children: [
          for (final (index, file) in files.indexed)
            TextButton(
              autofocus: index == 0,
              onPressed: () => Navigator.of(context).pop(file),
              style: TextButton.styleFrom(
                alignment: AlignmentDirectional.centerStart,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(file.path),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final numbers = NumberFormat.decimalPattern(locale);
    final sizes = NumberFormat('#,##0.#', locale);
    final media = widget.group.media;
    final metadata = <String>[
      if (media.year case final year?) '$year',
      if (media.rating case final rating?) '★ ${sizes.format(rating)}',
      ...media.genres,
    ];
    final description = media.description
        ?.replaceAll(RegExp('<[^>]+>'), '')
        .trim();

    return Scaffold(
      appBar: AppBar(title: Text(media.title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (media.posterUrl case final poster?)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Image.network(
                poster,
                width: 140,
                height: 190,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          if (metadata.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(metadata.join(' · ')),
            ),
          if (description != null && description.isNotEmpty)
            Text(description, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 24),
          Text(l10n.detailsReleases, style: theme.textTheme.titleLarge),
          for (final release in widget.group.torrents)
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: _openingRelease == null
                  ? () => _playRelease(release)
                  : null,
              trailing: identical(_openingRelease, release)
                  ? SizedBox.square(
                      dimension: 24,
                      child: TickerMode(
                        enabled: ModalRoute.isCurrentOf(context) ?? true,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: l10n.playbackPreparing,
                        ),
                      ),
                    )
                  : const Icon(Icons.play_arrow_rounded),
              title: Text(release.title),
              subtitle: Text(
                [
                  ?release.quality,
                  ...release.audioTracks,
                  if (release.sizeBytes > 0)
                    l10n.detailsSize(
                      sizes.format(release.sizeBytes / (1024 * 1024)),
                    ),
                  if (release.seeders > 0)
                    l10n.detailsSeeders(numbers.format(release.seeders)),
                ].join(' · '),
              ),
            ),
        ],
      ),
    );
  }
}
