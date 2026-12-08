import 'package:material_ui/material_ui.dart';
import 'package:tvbox_player/app/focus/tv_focusable_card.dart';
import 'package:tvbox_player/l10n/app_localizations.dart';

/// User library screen (favorites and watch history).
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        Text(
          l10n.libraryTitle,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            TvFocusableCard(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              onPressed: () {},
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.favorite_outline_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(l10n.libraryFavorites),
                ],
              ),
            ),
            TvFocusableCard(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              onPressed: () {},
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.history_rounded, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(l10n.libraryHistory),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          l10n.libraryEmpty,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: Colors.white.withValues(alpha: 0.72),
          ),
        ),
      ],
    );
  }
}
