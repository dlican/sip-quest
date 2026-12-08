import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme/palette.dart';
import '../widgets/pixel_ui.dart';
import '../widgets/sprites.dart';
import 'feedback_screen.dart';
import '../l10n/l10n.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return PixelScaffold(
      title: 'About',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const Center(child: FencersLogo()),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'YFT GAMING',
              style: PixelFonts.title(pal.primary, size: 22).copyWith(
                shadows: [Shadow(color: pal.secondary, offset: const Offset(3, 3))],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(child: Text(tr(context, 'the developer'), style: PixelFonts.body(pal.textDim, size: 22))),
          const SizedBox(height: 20),
          PixelBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr(context, 'HI, WE\'RE YFT GAMING!'), style: PixelFonts.title(pal.accent, size: 12)),
                const SizedBox(height: 10),
                Text(
                  tr(
                    context,
                    'Some of our best nights are spent with friends playing party games: shouting out clues, bluffing our way through rounds and laughing until it hurts.',
                  ),
                  style: PixelFonts.body(pal.text),
                ),
                const SizedBox(height: 10),
                Text(
                  tr(
                    context,
                    'Party Party is the collection of the games we actually play. We put them all in one app so you can share the fun too. Grab your friends, pass the phone and have a great time!',
                  ),
                  style: PixelFonts.body(pal.text),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PixelButton(
            label: 'Send feedback',
            expand: true,
            size: 11,
            color: pal.secondary,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FeedbackScreen())),
          ),
          const SizedBox(height: 16),
          Text(
            tr(context, 'Made with love by YFT Gaming.'),
            textAlign: TextAlign.center,
            style: PixelFonts.body(pal.textDim, size: 20),
          ),
        ],
      ),
    );
  }
}

/// The YFT Gaming fencers. Their blades clash and spark on a loop.
class FencersLogo extends StatefulWidget {
  const FencersLogo({super.key, this.pixel = 7});
  final double pixel;

  @override
  State<FencersLogo> createState() => _FencersLogoState();
}

class _FencersLogoState extends State<FencersLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  // The spark goes out between clashes.
  static final _noSpark = Sprites.fencers.edit({
    for (var y = 0; y < Sprites.fencers.height; y++)
      for (var x = 0; x < Sprites.fencers.width; x++)
        if (Sprites.fencers.rows[y][x] == 'A') (x, y): '.',
  });

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final px = widget.pixel;
    return LayoutBuilder(
      builder: (context, box) {
        // Shrink to fit narrow screens, staying on whole pixels.
        final fit = (box.maxWidth / Sprites.fencers.width).floorToDouble();
        final p = fit < px ? fit.clamp(2.0, px) : px;
        return AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final clash = t < 0.35;
            // Fixed height so the hop doesn't nudge the page.
            return SizedBox(
              height: (Sprites.fencers.height + 1) * p,
              child: Padding(
                padding: EdgeInsets.only(top: clash ? 0 : p),
                child: PixelSprite(clash ? Sprites.fencers : _noSpark, pixel: p),
              ),
            );
          },
        );
      },
    );
  }
}
