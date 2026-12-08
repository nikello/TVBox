import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tvbox_player/data/local/secure_credentials_storage.dart';
import 'package:tvbox_player/data/tracker/tracker_repository.dart';
import 'package:tvbox_player/domain/models/tracker_config.dart';
import 'package:tvbox_player/l10n/app_localizations.dart';

class TrackerSettings extends ConsumerWidget {
  const TrackerSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final trackers = ref.watch(trackersProvider);
    final activeId = ref.watch(activeTrackerIdProvider);
    final repository = ref.read(trackerRepositoryProvider);

    return trackers.when(
      data: (items) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final tracker in items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tracker.name),
              subtitle: tracker.id == activeId
                  ? Text(l10n.catalogActiveTracker)
                  : null,
              onTap: tracker.type == TrackerType.torznab
                  ? () => _editTracker(context, repository, tracker)
                  : null,
              trailing: Switch(
                value: tracker.isEnabled,
                onChanged: (enabled) async {
                  try {
                    await repository.saveTracker(
                      tracker.copyWith(isEnabled: enabled),
                    );
                  } catch (_) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.settingsSaveError)),
                    );
                  }
                },
              ),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => _editTracker(context, repository),
            icon: const Icon(Icons.add),
            label: Text(l10n.trackerAddTorznab),
          ),
        ],
      ),
      error: (_, _) => ListTile(
        title: Text(l10n.trackerLoadError),
        trailing: TextButton(
          onPressed: () => ref.invalidate(trackersProvider),
          child: Text(l10n.retryAction),
        ),
      ),
      loading: () => const LinearProgressIndicator(),
    );
  }

  Future<void> _editTracker(
    BuildContext context,
    TrackerRepository repository, [
    TrackerConfig? tracker,
  ]) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _TorznabDialog(repository: repository, tracker: tracker),
    );
  }
}

class _TorznabDialog extends StatefulWidget {
  const _TorznabDialog({required this.repository, required this.tracker});

  final TrackerRepository repository;
  final TrackerConfig? tracker;

  @override
  State<_TorznabDialog> createState() => _TorznabDialogState();
}

class _TorznabDialogState extends State<_TorznabDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.tracker?.name);
  late final _url = TextEditingController(text: widget.tracker?.baseUrl);
  late final _mirrors = TextEditingController(
    text: widget.tracker?.mirrors.join('\n'),
  );
  final _key = TextEditingController();
  late final String _id =
      widget.tracker?.id ??
      'torznab_${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 32)}';
  bool _saving = false;
  bool _saveFailed = false;

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    _mirrors.dispose();
    _key.dispose();
    super.dispose();
  }

  bool _validUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        !uri.queryParameters.keys.any((key) => key.toLowerCase() == 'apikey') &&
        !uri.hasFragment;
  }

  List<String> _parseMirrors(String value) => value
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toSet()
      .toList();

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    final url = _url.text.trim();
    final apiKey = _key.text.trim();
    final original =
        widget.tracker ??
        TrackerConfig(
          id: _id,
          name: '',
          baseUrl: '',
          type: TrackerType.torznab,
        );
    final mirrors = _parseMirrors(_mirrors.text)..remove(url);
    final originalUrls = original.candidateUrls.toSet();
    final keepApiKey =
        apiKey.isEmpty &&
        originalUrls.contains(url) &&
        mirrors.every(originalUrls.contains);
    final tracker = original.copyWith(
      name: _name.text.trim(),
      baseUrl: url,
      mirrors: mirrors,
      authConfig: keepApiKey
          ? original.authConfig
          : apiKey.isEmpty
          ? const TrackerAuthConfig()
          : const TrackerAuthConfig(
              mode: TrackerAuthMode.apiKey,
              requiresCredentials: true,
            ),
    );
    try {
      await widget.repository.saveTracker(
        tracker,
        credentials: keepApiKey || (widget.tracker == null && apiKey.isEmpty)
            ? null
            : TrackerCredentials(apiKey: apiKey),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        title: Text(
          widget.tracker == null
              ? l10n.trackerAddTorznab
              : l10n.trackerEditTorznab,
        ),
        scrollable: true,
        content: SizedBox(
          width: 450,
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  autofocus: true,
                  enabled: !_saving,
                  controller: _name,
                  decoration: InputDecoration(labelText: l10n.trackerName),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.trackerRequiredField
                      : null,
                ),
                TextFormField(
                  enabled: !_saving,
                  controller: _url,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(labelText: l10n.trackerEndpoint),
                  validator: (value) => _validUrl(value?.trim() ?? '')
                      ? null
                      : l10n.trackerInvalidEndpoint,
                ),
                TextFormField(
                  enabled: !_saving,
                  controller: _mirrors,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: l10n.trackerMirrors),
                  validator: (value) =>
                      _parseMirrors(value ?? '').every(_validUrl)
                      ? null
                      : l10n.trackerInvalidEndpoint,
                ),
                TextFormField(
                  enabled: !_saving,
                  controller: _key,
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText: l10n.trackerApiKey,
                    helperText: widget.tracker != null
                        ? l10n.trackerKeepApiKey
                        : null,
                  ),
                ),
                if (_saving) const LinearProgressIndicator(),
                if (_saveFailed) Text(l10n.settingsSaveError),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.saveAction),
          ),
        ],
      ),
    );
  }
}
