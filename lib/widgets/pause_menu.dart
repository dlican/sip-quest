import 'package:flutter/material.dart';

import '../app_state.dart';
import '../screens/settings_screen.dart';
import '../theme/palette.dart';
import 'motion.dart';
import 'pixel_ui.dart';
import '../l10n/l10n.dart';

/// True while the pause menu is open. Game clocks skip their ticks while it
/// is set, so a timer picks up exactly where it stopped.
class GamePause {
  GamePause._();
  static final ValueNotifier<bool> paused = ValueNotifier(false);
  static bool get isPaused => paused.value;
}

/// The in-game pause menu: resume, how to play, sound and style settings,
/// or leave the game.
Future<void> showPauseMenu(BuildContext context, {VoidCallback? onHelp}) async {
  GamePause.paused.value = true;
  final exit = await showPixelDialog<bool>(
    context: context,
    builder: (_) => _PauseMenu(onHelp: onHelp),
  );
  GamePause.paused.value = false;
  if (exit == true && context.mounted) Navigator.of(context).maybePop();
}

class _PauseMenu extends StatelessWidget {
  const _PauseMenu({this.onHelp});
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final pal = app.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Material(
            type: MaterialType.transparency,
            child: PixelBox(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(tr(context, 'PAUSED'), textAlign: TextAlign.center, style: PixelFonts.title(pal.accent, size: 20)),
                    const SizedBox(height: 16),
                    PixelButton(label: 'Resume', expand: true, onTap: () => Navigator.of(context).pop(false)),
                    if (onHelp != null) ...[
                      const SizedBox(height: 10),
                      PixelButton(
                        label: 'How to play',
                        expand: true,
                        size: 11,
                        color: pal.secondary,
                        onTap: () {
                          Navigator.of(context).pop(false);
                          onHelp!();
                        },
                      ),
                    ],
                    const SizedBox(height: 10),
                    PixelButton(
                      label: 'Exit game',
                      expand: true,
                      size: 11,
                      color: pal.panel,
                      textColor: pal.text,
                      onTap: () => Navigator.of(context).pop(true),
                    ),
                    const SoundSettings(),
                    const SizedBox(height: 18),
                    PixelButton(
                      label: tr(context, 'Style: {style}', {'style': tr(context, pal.name)}),
                      size: 11,
                      expand: true,
                      color: pal.accent,
                      onTap: app.cyclePalette,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
