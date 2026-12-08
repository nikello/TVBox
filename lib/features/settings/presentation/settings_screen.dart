import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tvbox_player/app/focus/tv_focusable_card.dart';
import 'package:tvbox_player/app/shell/app_shell.dart';
import 'package:tvbox_player/core/constants/app_constants.dart';
import 'package:tvbox_player/data/local/app_settings_repository.dart';
import 'package:tvbox_player/data/torrent/torrent_engine_provider.dart';
import 'package:tvbox_player/domain/models/app_settings.dart';
import 'package:tvbox_player/domain/torrent/torrent_engine.dart';
import 'package:tvbox_player/features/settings/presentation/tracker_settings.dart';
import 'package:tvbox_player/l10n/app_localizations.dart';

enum _SettingsCategory {
  trackers,
  network,
  cache,
  player,
  interfaceLang,
  diagnostics,
}

/// Two-column (TV/Desktop) or single-column (Mobile) settings screen.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  _SettingsCategory _selectedCategory = _SettingsCategory.interfaceLang;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settingsAsync = ref.watch(appSettingsProvider);
    final settings = settingsAsync.value ?? const AppSettings();
    final isWide =
        MediaQuery.sizeOf(context).width >= AppShell.tvBreakpointWidth;

    final categories = <({_SettingsCategory id, IconData icon, String title})>[
      (
        id: _SettingsCategory.trackers,
        icon: Icons.dns_outlined,
        title: l10n.settingsCategoryTrackers,
      ),
      (
        id: _SettingsCategory.network,
        icon: Icons.speed_rounded,
        title: l10n.settingsCategoryNetwork,
      ),
      (
        id: _SettingsCategory.cache,
        icon: Icons.storage_rounded,
        title: l10n.settingsCategoryCache,
      ),
      (
        id: _SettingsCategory.player,
        icon: Icons.play_circle_outline_rounded,
        title: l10n.settingsCategoryPlayer,
      ),
      (
        id: _SettingsCategory.interfaceLang,
        icon: Icons.translate_rounded,
        title: l10n.settingsCategoryInterface,
      ),
      (
        id: _SettingsCategory.diagnostics,
        icon: Icons.info_outline_rounded,
        title: l10n.settingsCategoryDiagnostics,
      ),
    ];

    final categoryList = ListView.separated(
      shrinkWrap: !isWide,
      physics: isWide ? null : const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = categories[index];
        final isSelected = item.id == _selectedCategory;
        return TvFocusableCard(
          borderRadius: 12,
          focusScale: 1.02,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          onPressed: () => setState(() => _selectedCategory = item.id),
          child: Row(
            children: <Widget>[
              Icon(
                item.icon,
                color: isSelected
                    ? theme.colorScheme.primary
                    : Colors.white.withValues(alpha: 0.72),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? theme.colorScheme.primary : null,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    final detailsPane = _SettingsDetailsPane(
      category: _selectedCategory,
      settings: settings,
    );

    if (isWide) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.settingsTitle,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(width: 280, child: categoryList),
                  const SizedBox(width: 24),
                  Expanded(child: SingleChildScrollView(child: detailsPane)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        Text(
          l10n.settingsTitle,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        categoryList,
        const SizedBox(height: 24),
        detailsPane,
      ],
    );
  }
}

class _SettingsDetailsPane extends ConsumerWidget {
  const _SettingsDetailsPane({required this.category, required this.settings});

  final _SettingsCategory category;
  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(appSettingsProvider.notifier);

    switch (category) {
      case _SettingsCategory.trackers:
        return _SectionCard(
          title: l10n.settingsCategoryTrackers,
          children: <Widget>[const TrackerSettings()],
        );

      case _SettingsCategory.network:
        return _SectionCard(
          title: l10n.settingsCategoryNetwork,
          children: <Widget>[
            _OptionGroupTitle(l10n.settingsEngineMode),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                _ChoiceChipCard(
                  label: l10n.settingsEngineEmbedded,
                  selected: settings.engineMode == TorrentEngineMode.embedded,
                  onTap: () =>
                      controller.setEngineMode(TorrentEngineMode.embedded),
                ),
                _ChoiceChipCard(
                  label: l10n.settingsEngineTorrServer,
                  selected: settings.engineMode == TorrentEngineMode.torrServer,
                  onTap: () =>
                      controller.setEngineMode(TorrentEngineMode.torrServer),
                ),
              ],
            ),
            if (settings.engineMode == TorrentEngineMode.torrServer)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsTorrServerUrl),
                subtitle: Text(settings.torrServerUrl),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () async {
                  final url = await _editTorrServerUrl(context);
                  if (url != null && context.mounted) {
                    await controller.setTorrServerUrl(url);
                  }
                },
              ),
            if (settings.engineMode == TorrentEngineMode.torrServer)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton(
                  onPressed: () => _testTorrServer(
                    context,
                    ref.read(torrentEngineProvider).healthCheck(),
                  ),
                  child: Text(l10n.settingsTestTorrServer),
                ),
              ),
            const SizedBox(height: 20),
            _OptionGroupTitle(l10n.settingsDownloadLimit),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <int>[0, 1920, 3840, 6400, 12800]
                  .map((kbps) {
                    final label = kbps == 0
                        ? l10n.settingsUnlimited
                        : l10n.speedMbps((kbps * 8) ~/ 1024);
                    return _ChoiceChipCard(
                      label: label,
                      selected: settings.downloadLimitKbps == kbps,
                      onTap: () => controller.setDownloadLimitKbps(kbps),
                    );
                  })
                  .toList(growable: false),
            ),
            const SizedBox(height: 20),
            _OptionGroupTitle(l10n.settingsUploadLimit),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <int>[0, 640, 1024, 2560]
                  .map((kbps) {
                    final label = kbps == 0
                        ? l10n.settingsUnlimited
                        : l10n.speedKbps(kbps);
                    return _ChoiceChipCard(
                      label: label,
                      selected: settings.uploadLimitKbps == kbps,
                      onTap: () => controller.setUploadLimitKbps(kbps),
                    );
                  })
                  .toList(growable: false),
            ),
          ],
        );

      case _SettingsCategory.cache:
        return _SectionCard(
          title: l10n.settingsCategoryCache,
          children: <Widget>[
            _OptionGroupTitle(l10n.settingsCacheLimit),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <int>[256, 512, 1024, 2048, 5120]
                  .map((mb) {
                    return _ChoiceChipCard(
                      label: l10n.sizeMb(mb),
                      selected: settings.cacheLimitMb == mb,
                      onTap: () => controller.updateSettings(
                        (current) => current.copyWith(cacheLimitMb: mb),
                      ),
                    );
                  })
                  .toList(growable: false),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsAutoClearCache),
              value: settings.autoClearCache,
              onChanged: controller.setAutoClearCache,
            ),
          ],
        );

      case _SettingsCategory.player:
        return _SectionCard(
          title: l10n.settingsCategoryPlayer,
          children: <Widget>[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsHwDecoding),
              value: settings.hwDecoding,
              onChanged: controller.setHwDecoding,
            ),
            const SizedBox(height: 12),
            _OptionGroupTitle(l10n.settingsDefaultAudioLang),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children:
                  <({String code, String label})>[
                        (code: 'ru', label: l10n.settingsLanguageRu),
                        (code: 'en', label: l10n.settingsLanguageEn),
                      ]
                      .map((item) {
                        return _ChoiceChipCard(
                          label: item.label,
                          selected: settings.defaultAudioLang == item.code,
                          onTap: () => controller.updateSettings(
                            (current) =>
                                current.copyWith(defaultAudioLang: item.code),
                          ),
                        );
                      })
                      .toList(growable: false),
            ),
            const SizedBox(height: 16),
            _OptionGroupTitle(l10n.settingsDefaultSubLang),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children:
                  <({String code, String label})>[
                        (code: 'off', label: l10n.settingsSubtitleOff),
                        (code: 'ru', label: l10n.settingsLanguageRu),
                        (code: 'en', label: l10n.settingsLanguageEn),
                      ]
                      .map((item) {
                        return _ChoiceChipCard(
                          label: item.label,
                          selected: settings.defaultSubLang == item.code,
                          onTap: () => controller.updateSettings(
                            (current) =>
                                current.copyWith(defaultSubLang: item.code),
                          ),
                        );
                      })
                      .toList(growable: false),
            ),
          ],
        );

      case _SettingsCategory.interfaceLang:
        return _SectionCard(
          title: l10n.settingsCategoryInterface,
          children: <Widget>[
            _OptionGroupTitle(l10n.settingsLanguage),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children:
                  <({String code, String label})>[
                        (code: 'system', label: l10n.settingsLanguageSystem),
                        (code: 'ru', label: l10n.settingsLanguageRu),
                        (code: 'en', label: l10n.settingsLanguageEn),
                      ]
                      .map((item) {
                        return _ChoiceChipCard(
                          label: item.label,
                          selected: settings.languageCode == item.code,
                          onTap: () => controller.setLanguageCode(item.code),
                        );
                      })
                      .toList(growable: false),
            ),
            const SizedBox(height: 20),
            _OptionGroupTitle(l10n.settingsUiMode),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children:
                  <({UiLayoutMode mode, String label})>[
                        (
                          mode: UiLayoutMode.auto,
                          label: l10n.settingsUiModeAuto,
                        ),
                        (mode: UiLayoutMode.tv, label: l10n.settingsUiModeTv),
                        (
                          mode: UiLayoutMode.mobile,
                          label: l10n.settingsUiModeMobile,
                        ),
                      ]
                      .map((item) {
                        return _ChoiceChipCard(
                          label: item.label,
                          selected: settings.uiMode == item.mode,
                          onTap: () => controller.setUiMode(item.mode),
                        );
                      })
                      .toList(growable: false),
            ),
          ],
        );

      case _SettingsCategory.diagnostics:
        return _SectionCard(
          title: l10n.settingsCategoryDiagnostics,
          children: <Widget>[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsAppVersion),
              trailing: const Text(AppConstants.appVersion),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsTorrServerUrl),
              trailing: Text(settings.torrServerUrl),
            ),
          ],
        );
    }
  }

  Future<String?> _editTorrServerUrl(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    var address = settings.torrServerUrl;
    return showDialog<String>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final material = MaterialLocalizations.of(context);

        void save() {
          if (formKey.currentState?.validate() == true) {
            Navigator.of(context).pop(Uri.parse(address.trim()).toString());
          }
        }

        return AlertDialog(
          title: Text(l10n.settingsTorrServerUrl),
          content: Form(
            key: formKey,
            child: TextFormField(
              initialValue: address,
              autofocus: true,
              keyboardType: TextInputType.url,
              onChanged: (value) => address = value,
              onFieldSubmitted: (_) => save(),
              validator: (value) {
                final uri = Uri.tryParse(value?.trim() ?? '');
                if (uri == null ||
                    (!uri.isScheme('http') && !uri.isScheme('https')) ||
                    uri.host.isEmpty ||
                    uri.hasQuery ||
                    uri.hasFragment) {
                  return l10n.settingsInvalidTorrServerUrl;
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(material.cancelButtonLabel),
            ),
            FilledButton(
              onPressed: save,
              child: Text(material.saveButtonLabel),
            ),
          ],
        );
      },
    );
  }

  Future<void> _testTorrServer(
    BuildContext context,
    Future<EngineHealth> check,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(l10n.settingsTestTorrServer),
          content: FutureBuilder<EngineHealth>(
            future: check,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const LinearProgressIndicator();
              }
              final health = snapshot.data;
              if (health == null || !health.isReachable) {
                return Text(l10n.settingsTorrServerUnreachable);
              }
              return Text(
                [l10n.settingsTorrServerReachable, ?health.version].join('\n'),
              );
            },
          ),
          actions: [
            TextButton(
              autofocus: true,
              onPressed: () => Navigator.of(context).pop(),
              child: Text(MaterialLocalizations.of(context).closeButtonLabel),
            ),
          ],
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _OptionGroupTitle extends StatelessWidget {
  const _OptionGroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: Colors.white.withValues(alpha: 0.78)),
      ),
    );
  }
}

class _ChoiceChipCard extends StatelessWidget {
  const _ChoiceChipCard({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TvFocusableCard(
      borderRadius: 20,
      focusScale: 1.03,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      onPressed: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            selected ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 16,
            color: selected
                ? theme.colorScheme.primary
                : Colors.white.withValues(alpha: 0.55),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? theme.colorScheme.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}
