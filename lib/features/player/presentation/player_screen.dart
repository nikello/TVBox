import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:tvbox_player/l10n/app_localizations.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({
    super.key,
    required this.title,
    required this.streamUrl,
    required this.hardwareDecoding,
  });

  final String title;
  final Uri streamUrl;
  final bool hardwareDecoding;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  Player? _player;
  VideoController? _controller;
  StreamSubscription<String>? _errors;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    try {
      final player = _player = Player();
      _controller = VideoController(
        player,
        configuration: VideoControllerConfiguration(
          hwdec: widget.hardwareDecoding ? null : 'no',
        ),
      );
      _errors = player.stream.error.listen((_) => _showError());
      await player.open(Media(widget.streamUrl.toString()));
    } catch (_) {
      _showError();
    }
  }

  void _showError() {
    if (mounted && !_failed) setState(() => _failed = true);
  }

  @override
  void dispose() {
    unawaited(_errors?.cancel());
    unawaited(_player?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (controller != null) Video(controller: controller),
          if (_failed)
            ColoredBox(
              color: Colors.black,
              child: Center(
                child: Text(AppLocalizations.of(context).playbackPlayerError),
              ),
            ),
        ],
      ),
    );
  }
}
