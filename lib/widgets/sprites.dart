import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme/palette.dart';

/// Pixel art is stored as rows of characters so it can be edited by hand and
/// re-coloured by the active palette. '.' is transparent.
///   P primary   S secondary   A accent   T text   K outline (card black)
///   R card red  W card face   D panel    B background
class Sprite {
  const Sprite(this.rows);
  final List<String> rows;
  int get width => rows.first.length;
  int get height => rows.length;

  /// A copy with some pixels repainted, keyed by (x, y). Handy for animation
  /// frames that differ from the base art by a few pixels.
  Sprite edit(Map<(int, int), String> pixels) {
    final out = [for (final r in rows) r.split('')];
    pixels.forEach((at, c) {
      final (x, y) = at;
      if (y < out.length && x < out[y].length) out[y][x] = c;
    });
    return Sprite([for (final r in out) r.join()]);
  }
}

Color? spriteColor(String c, SipPalette p) => switch (c) {
      'P' => p.primary,
      'S' => p.secondary,
      'A' => p.accent,
      'T' => p.text,
      'K' => p.cardBlack,
      'R' => p.cardRed,
      'W' => p.cardFace,
      'D' => p.panel,
      'B' => p.bg,
      _ => null,
    };

class PixelSprite extends StatelessWidget {
  const PixelSprite(this.sprite, {super.key, this.pixel = 4, this.tint});

  final Sprite sprite;
  final double pixel;

  /// Optional per-character colour override (e.g. to tint a horse).
  final Map<String, Color>? tint;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return CustomPaint(
      size: Size(sprite.width * pixel, sprite.height * pixel),
      painter: _SpritePainter(sprite, pixel, pal, tint),
    );
  }
}

class _SpritePainter extends CustomPainter {
  _SpritePainter(this.sprite, this.pixel, this.pal, this.tint);
  final Sprite sprite;
  final double pixel;
  final SipPalette pal;
  final Map<String, Color>? tint;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < sprite.height; y++) {
      final row = sprite.rows[y];
      for (var x = 0; x < row.length; x++) {
        final ch = row[x];
        final color = tint?[ch] ?? spriteColor(ch, pal);
        if (color == null) continue;
        paint.color = color;
        // +0.5 overlap avoids hairline gaps between pixels on some densities.
        canvas.drawRect(
            Rect.fromLTWH(x * pixel, y * pixel, pixel + 0.5, pixel + 0.5),
            paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SpritePainter old) =>
      old.sprite != sprite || old.pal != pal || old.pixel != pixel || old.tint != tint;
}

class Sprites {
  static const crown = Sprite([
    'A....A....A',
    'AA..AAA..AA',
    'AAA.AAA.AAA',
    'AAAAAAAAAAA',
    'ARAAASAAARA',
    'AAAAAAAAAAA',
    '.TTTTTTTTT.',
  ]);

  static const crownEmpty = Sprite([
    'D....D....D',
    'DD..DDD..DD',
    'DDD.DDD.DDD',
    'DDDDDDDDDDD',
    'DDDDDDDDDDD',
    'DDDDDDDDDDD',
    '.DDDDDDDDD.',
  ]);

  static const die = Sprite([
    '.KKKKKKKKKK...',
    'KWWWWWWWWWWK..',
    'KWPPWWWWPPWKS.',
    'KWPPWWWWPPWKSS',
    'KWWWWWWWWWWKSS',
    'KWWWWPPWWWWKSS',
    'KWWWWPPWWWWKSS',
    'KWWWWWWWWWWKSS',
    'KWPPWWWWPPWKSS',
    'KWPPWWWWPPWKSS',
    'KWWWWWWWWWWKSS',
    '.KKKKKKKKKKSSS',
    '..SSSSSSSSSSSS',
    '...SSSSSSSSSS.',
  ]);

  /// YFT Gaming's logo: two fencers crossing blades.
  static const fencers = Sprite([
    '.......WWWW..........AA..........WWWW.......',
    '......WWWWKK...TT...A..A...TT...KKWWWW......',
    '..WW..WWWKKK.....TT..AA..TT.....KKKWWW..WW..',
    '..WW..WWWWKK.......TT..TT.......KKWWWW..WW..',
    '...W...WWWW..........TT..........WWWW...W...',
    '...W....WWW......T.TT..TT.T......WWW....W...',
    '...WWWWWWWWWWWWPPTT......TTSSWWWWWWWWWWWW...',
    '........WWW......T........T......WWW........',
    '........WWW......................WWW........',
    '........WWW......................WWW........',
    '........PPP......................SSS........',
    '.......WW.WW....................WW.WW.......',
    '......WW...WW..................WW...WW......',
    '.....WW.....WW................WW.....WW.....',
    '....WW.......WW..............WW.......WW....',
    '...WW........WW..............WW........WW...',
    '...WW........WW..............WW........WW...',
    '..PPP........PPP............SSS........SSS..',
  ]);

  static const fishbowl = Sprite([
    '..TTTTTTTTT..',
    '...T.....T...',
    '..T.W..W..T..',
    '.T..W.W.W..T.',
    'TSSSSSSSSSWST',
    'TSASSAAASSSST',
    'TSSAAAABASSST',
    'TSASSAAASSSST',
    '.TSSSSSSSSST.',
    '..TSSSSSSST..',
    '...TTTTTTT...',
    '..TTTTTTTTT..',
  ]);

  static const spy = Sprite([
    '...SSSSS...',
    '...SSSSS...',
    '..AAAAAAA..',
    'SSSSSSSSSSS',
    '..WWWWWWW..',
    '.KKKKWKKKK.',
    '.KKKKWKKKK.',
    '..WWWWWWW..',
    '..WWKKKWW..',
    '...WWWWW...',
  ]);

  static const dial = Sprite([
    '....TTTTT....',
    '..TTSSAPPTT..',
    '.TSS..A..PPT.',
    'TS....A....PT',
    'T.....A.....T',
    'T....TTT....T',
    'TTTTTTTTTTTTT',
  ]);

  static const moon = Sprite([
    '...AAAA...P',
    '.AAAA.....',
    '.AAA....P.',
    'AAAA......',
    'AAAA......',
    'AAAA......',
    'AAAA......',
    '.AAAA.....',
    '.AAAAAA...',
    '...AAAA...',
  ]);

  static const question = Sprite([
    '..SSSSS..',
    '.SS...SS.',
    '.SS...SS.',
    '.....SS..',
    '....SS...',
    '....SS...',
    '.........',
    '....SS...',
    '....SS...',
  ]);

  static const eye = Sprite([
    '...TTTTT...',
    '.TTWWWWWTT.',
    'TWWWPPPWWWT',
    'TWWPPKPPWWT',
    'TWWWPPPWWWT',
    '.TTWWWWWTT.',
    '...TTTTT...',
  ]);

  static const horse = Sprite([
    '.........TT.',
    '........TAAT',
    '.......TAAAA',
    'TT....TAAATT',
    'TAT.TTAAAT..',
    '.TAAAAAAAT..',
    '..TAAAAAAT..',
    '..TATTTTAT..',
    '..TT....TT..',
  ]);

  static const mask = Sprite([
    '.TTTTTTTTT.',
    'TSSSSSSSSST',
    'TSTTSSSTTST',
    'TSSSSSSSSST',
    'TSSSSSSSSST',
    'TSSTSSSTSST',
    '.TSSTTTSST.',
    '..TSSSSST..',
    '...TTTTT...',
  ]);

  static const coinHeads = Sprite([
    '..AAAAA..',
    '.AAAAAAA.',
    'AAATTTAAA',
    'AATAAATAA',
    'AATAAATAA',
    'AATAAATAA',
    'AAATTTAAA',
    '.AAAAAAA.',
    '..AAAAA..',
  ]);

  static const coinTails = Sprite([
    '..AAAAA..',
    '.AAAAAAA.',
    'AATTTTTAA',
    'AAAATAAAA',
    'AAAATAAAA',
    'AAAATAAAA',
    'AAAATAAAA',
    '.AAAAAAA.',
    '..AAAAA..',
  ]);

  static const flag = Sprite([
    'TKTKTK',
    'KTKTKT',
    'TKTKTK',
    'KTKTKT',
    'T.....',
    'T.....',
    'T.....',
  ]);

  static const heart = Sprite([
    '.RR.RR.',
    'RRRRRRR',
    'RRRRRRR',
    'RRRRRRR',
    '.RRRRR.',
    '..RRR..',
    '...R...',
  ]);

  static const diamond = Sprite([
    '...R...',
    '..RRR..',
    '.RRRRR.',
    'RRRRRRR',
    '.RRRRR.',
    '..RRR..',
    '...R...',
  ]);

  static const spade = Sprite([
    '...K...',
    '..KKK..',
    '.KKKKK.',
    'KKKKKKK',
    'KKKKKKK',
    '..KKK..',
    '.KKKKK.',
  ]);

  static const club = Sprite([
    '..KKK..',
    '..KKK..',
    'KKKKKKK',
    'KKKKKKK',
    'KK.K.KK',
    '...K...',
    '.KKKKK.',
  ]);

  static const bus = Sprite([
    '.TTTTTTTTTT.',
    'TAAAAAAAAAAT',
    'TASSATSSATST',
    'TASSATSSATST',
    'TAAAAAAAAAAT',
    'TAAAAAAAAAAT',
    'TTTTTTTTTTTT',
    '.TKT....TKT.',
    '..T......T..',
  ]);

  static const bomb = Sprite([
    '.......A.A',
    '........A.',
    '.......T..',
    '...TTTTT..',
    '..TDDDDDT.',
    '.TDWDDDDDT',
    '.TWDDDDDDT',
    '.TDDDDDDDT',
    '.TDDDDDDDT',
    '..TDDDDDT.',
    '...TTTTT..',
  ]);

  static const boom = Sprite([
    'A...A...A..',
    '.A..P..A...',
    '..APPPA....',
    'APPPAPPPA..',
    '..APPPA....',
    '.A..P..A...',
    'A...A...A..',
  ]);

  /// A party guest for how-to-play demos. Tint 'A' to tell people apart.
  static const head = Sprite([
    '..TTTTT..',
    '.TAAAAAT.',
    'TAAAAAAAT',
    'TAKAAAKAT',
    'TAAAAAAAT',
    'TAAKKKAAT',
    '.TAAAAAT.',
    '..TTTTT..',
  ]);

  static const check = Sprite([
    '......S',
    '.....SS',
    'S...SS.',
    'SS.SS..',
    '.SSS...',
    '..S....',
  ]);

  static const cross = Sprite([
    'PP...PP',
    '.PP.PP.',
    '..PPP..',
    '.PP.PP.',
    'PP...PP',
  ]);

  static const gear = Sprite([
    '...TT...',
    '.T.TT.T.',
    '..TTTT..',
    'TTT..TTT',
    'TTT..TTT',
    '..TTTT..',
    '.T.TT.T.',
    '...TT...',
  ]);
}
