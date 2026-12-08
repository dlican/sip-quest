import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_state.dart';
import '../l10n/l10n.dart';
import '../theme/palette.dart';
import '../widgets/pixel_ui.dart';

/// Where suggestions and bug reports go.
const feedbackEmail = 'yftgamers@gmail.com';

/// There's no server, so feedback opens the player's email app with the
/// message filled in, plus the style and language to help with bug reports.
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _ctrl = TextEditingController();
  bool _bug = false;
  bool _noMailApp = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// The mailto link for the current message.
  Uri get _mail {
    final app = context.app;
    final kind = _bug ? 'Bug report' : 'Suggestion';
    final body = '${_ctrl.text.trim()}\n\n---\nParty Party · ${app.palette.name} · ${app.language}';
    // Uri's queryParameters would encode spaces as '+', which mail apps show
    // literally, so encode each part by hand.
    return Uri.parse(
      'mailto:$feedbackEmail?subject=${Uri.encodeComponent('Party Party: $kind')}&body=${Uri.encodeComponent(body)}',
    );
  }

  Future<void> _send() async {
    var opened = false;
    try {
      opened = await launchUrl(_mail);
    } catch (_) {
      opened = false;
    }
    if (mounted) setState(() => _noMailApp = !opened);
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return PixelScaffold(
      title: 'Feedback',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            tr(context, 'Got an idea for a game, or found a bug? Tell us! We read every message.'),
            style: PixelFonts.body(pal.text),
          ),
          const SizedBox(height: 18),
          Text(tr(context, 'WHAT IS IT?'), style: PixelFonts.title(pal.textDim, size: 10)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              PixelChip(label: 'Suggestion', selected: !_bug, onTap: () => setState(() => _bug = false)),
              PixelChip(label: 'Bug report', selected: _bug, onTap: () => setState(() => _bug = true)),
            ],
          ),
          const SizedBox(height: 16),
          PixelBox(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: TextField(
              key: const Key('feedback-text'),
              controller: _ctrl,
              minLines: 5,
              maxLines: 10,
              textCapitalization: TextCapitalization.sentences,
              style: PixelFonts.body(pal.text, size: 24),
              cursorColor: pal.accent,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: tr(
                  context,
                  _bug ? 'What happened, and what were you doing?' : 'What would make Party Party better?',
                ),
                hintStyle: PixelFonts.body(pal.textDim, size: 24),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 16),
          PixelButton(
            label: 'Send email',
            expand: true,
            onTap: _ctrl.text.trim().isEmpty ? null : _send,
          ),
          if (_noMailApp) ...[
            const SizedBox(height: 12),
            PixelBox(
              borderColor: pal.accent,
              child: SelectableText(
                tr(context, 'No email app found. Write to us at {email}.', {'email': feedbackEmail}),
                style: PixelFonts.body(pal.accent),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            tr(context, 'This opens your email app. Nothing is sent until you hit send there.'),
            textAlign: TextAlign.center,
            style: PixelFonts.body(pal.textDim, size: 20),
          ),
        ],
      ),
    );
  }
}
