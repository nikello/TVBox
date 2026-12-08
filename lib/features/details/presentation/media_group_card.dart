import 'package:material_ui/material_ui.dart';
import 'package:tvbox_player/app/focus/tv_focusable_card.dart';
import 'package:tvbox_player/domain/tracker/tracker_provider.dart';
import 'package:tvbox_player/features/details/presentation/media_details_screen.dart';

class MediaGroupCard extends StatelessWidget {
  const MediaGroupCard({
    super.key,
    required this.group,
    this.showPoster = false,
  });

  final MediaGroup group;
  final bool showPoster;

  @override
  Widget build(BuildContext context) {
    final media = group.media;
    final poster = media.posterUrl;
    final subtitle = [
      if (media.year case final year?) '$year',
      ?group.bestQuality,
    ].join(' · ');
    const posterPlaceholder = Center(
      child: Icon(Icons.movie_outlined, size: 36),
    );

    return TvFocusableCard(
      focusScale: 1.02,
      padding: const EdgeInsets.all(12),
      onPressed: () async {
        await Navigator.of(context, rootNavigator: true).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => MediaDetailsScreen(group: group),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showPoster) ...[
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: poster != null
                    ? Image.network(
                        poster,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => posterPlaceholder,
                      )
                    : posterPlaceholder,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            media.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (subtitle.isNotEmpty)
            Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
