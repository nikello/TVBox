import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tvbox_player/data/local/app_settings_repository.dart';
import 'package:tvbox_player/domain/models/app_settings.dart';
import 'package:tvbox_player/l10n/app_localizations.dart';

/// Adaptive top-level navigation shell.
///
/// Uses an expandable left [NavigationRail] on TV/Desktop (width >= 840px or
/// [UiLayoutMode.tv]) and a bottom [NavigationBar] on compact screens.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const double tvBreakpointWidth = 840;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _railFocus = FocusNode(debugLabel: 'TV navigation rail');
  late final _contentTraversal = _TvContentTraversalPolicy(_focusRailAtEdge);
  bool _railHasFocus = false;

  @override
  void dispose() {
    _railFocus.dispose();
    super.dispose();
  }

  bool _focusRailAtEdge(TraversalDirection direction) {
    final railDirection = Directionality.of(context) == TextDirection.ltr
        ? TraversalDirection.left
        : TraversalDirection.right;
    if (direction != railDirection) return false;

    final selected = _railFocus.traversalDescendants.elementAtOrNull(
      widget.navigationShell.currentIndex,
    );
    if (selected == null) return false;
    selected.requestFocus();
    return true;
  }

  void _onSelectBranch(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  bool _shouldUseRail(double width, UiLayoutMode mode) {
    return switch (mode) {
      UiLayoutMode.tv => true,
      UiLayoutMode.mobile => false,
      UiLayoutMode.auto => width >= AppShell.tvBreakpointWidth,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final useRail = _shouldUseRail(screenWidth, settings.uiMode);

    final destinations =
        <({IconData icon, IconData selectedIcon, String label})>[
          (
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            label: l10n.navCatalog,
          ),
          (
            icon: Icons.search_outlined,
            selectedIcon: Icons.search_rounded,
            label: l10n.navSearch,
          ),
          (
            icon: Icons.bookmarks_outlined,
            selectedIcon: Icons.bookmarks_rounded,
            label: l10n.navLibrary,
          ),
          (
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings_rounded,
            label: l10n.navSettings,
          ),
        ];

    if (useRail) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: <Widget>[
              FocusTraversalGroup(
                child: Focus(
                  focusNode: _railFocus,
                  canRequestFocus: false,
                  onFocusChange: (hasFocus) {
                    if (_railHasFocus != hasFocus) {
                      setState(() => _railHasFocus = hasFocus);
                    }
                  },
                  child: NavigationRail(
                    extended: _railHasFocus,
                    minExtendedWidth: 208,
                    selectedIndex: widget.navigationShell.currentIndex,
                    onDestinationSelected: _onSelectBranch,
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Icon(
                        Icons.live_tv_rounded,
                        size: 32,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    destinations: destinations
                        .map(
                          (item) => NavigationRailDestination(
                            icon: Icon(item.icon),
                            selectedIcon: Icon(item.selectedIcon),
                            label: Text(item.label),
                          ),
                        )
                        .toList(growable: false),
                  ),
                ),
              ),
              const VerticalDivider(width: 1, thickness: 1),
              Expanded(
                child: FocusTraversalGroup(
                  policy: _contentTraversal,
                  child: widget.navigationShell,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(child: widget.navigationShell),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.navigationShell.currentIndex,
        onDestinationSelected: _onSelectBranch,
        destinations: destinations
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}

/// Allows directional focus to leave a branch's Navigator at the rail edge.
class _TvContentTraversalPolicy extends ReadingOrderTraversalPolicy {
  _TvContentTraversalPolicy(this.onEdge);

  final bool Function(TraversalDirection) onEdge;

  @override
  bool inDirection(FocusNode currentNode, TraversalDirection direction) {
    return super.inDirection(currentNode, direction) || onEdge(direction);
  }
}
