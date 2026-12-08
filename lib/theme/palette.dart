import 'package:flutter/material.dart';

/// A complete visual direction for the app. Every widget reads colours from
/// the active palette, so switching style re-skins the whole app at once.
class SipPalette {
  const SipPalette({
    required this.id,
    required this.name,
    required this.tagline,
    required this.bg,
    required this.bgAlt,
    required this.panel,
    required this.border,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.text,
    required this.textDim,
    required this.cardFace,
    required this.cardRed,
    required this.cardBlack,
    required this.cardBackA,
    required this.cardBackB,
    required this.scanlines,
  });

  final String id;
  final String name;
  final String tagline;
  final Color bg;
  final Color bgAlt;
  final Color panel;
  final Color border;
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color text;
  final Color textDim;
  final Color cardFace;
  final Color cardRed;
  final Color cardBlack;
  final Color cardBackA;
  final Color cardBackB;
  final bool scanlines;

  /// Direction 1: synthwave arcade cabinet. Loud, glowy, night-out energy.
  static const neon = SipPalette(
    id: 'neon',
    name: 'Neon Arcade',
    tagline: 'Synthwave cabinet, hot pink and cyan',
    bg: Color(0xFF0D0221),
    bgAlt: Color(0xFF190B3D),
    panel: Color(0xFF241250),
    border: Color(0xFF05D9E8),
    primary: Color(0xFFFF2A6D),
    secondary: Color(0xFF05D9E8),
    accent: Color(0xFFF9C80E),
    text: Color(0xFFF7F3FF),
    textDim: Color(0xFFA99BD1),
    cardFace: Color(0xFFFDF6E3),
    cardRed: Color(0xFFE63946),
    cardBlack: Color(0xFF1B1430),
    cardBackA: Color(0xFFFF2A6D),
    cardBackB: Color(0xFF7A0E3A),
    scanlines: true,
  );

  /// Direction 2: fantasy RPG tavern. Warm wood, parchment, candlelight.
  static const tavern = SipPalette(
    id: 'tavern',
    name: 'Pixel Tavern',
    tagline: 'RPG inn, wood, parchment and gold',
    bg: Color(0xFF24150D),
    bgAlt: Color(0xFF331F14),
    panel: Color(0xFF4A2C1A),
    border: Color(0xFFE8A33D),
    primary: Color(0xFFE8A33D),
    secondary: Color(0xFF7FB069),
    accent: Color(0xFFD94F30),
    text: Color(0xFFF4E4C1),
    textDim: Color(0xFFC2A27A),
    cardFace: Color(0xFFF4E4C1),
    cardRed: Color(0xFFB8322A),
    cardBlack: Color(0xFF2B1A12),
    cardBackA: Color(0xFF7FB069),
    cardBackB: Color(0xFF3E5E33),
    scanlines: false,
  );

  /// Direction 3: four-tone handheld. Minimal, nostalgic, very readable.
  static const pocket = SipPalette(
    id: 'pocket',
    name: 'Pocket Mono',
    tagline: '4-tone handheld green, clean and retro',
    bg: Color(0xFF0F380F),
    bgAlt: Color(0xFF173F17),
    panel: Color(0xFF306230),
    border: Color(0xFF9BBC0F),
    primary: Color(0xFF9BBC0F),
    secondary: Color(0xFF8BAC0F),
    accent: Color(0xFFC4E538),
    text: Color(0xFFE0F8D0),
    textDim: Color(0xFF8BAC0F),
    cardFace: Color(0xFFE0F8D0),
    cardRed: Color(0xFF0F380F),
    cardBlack: Color(0xFF0F380F),
    cardBackA: Color(0xFF306230),
    cardBackB: Color(0xFF0F380F),
    scanlines: true,
  );

  /// Direction 4: old green-screen's warmer cousin. One colour, lots of glow.
  static const amber = SipPalette(
    id: 'amber',
    name: 'Amber Terminal',
    tagline: 'Monochrome CRT, glowing amber on black',
    bg: Color(0xFF1A0F00),
    bgAlt: Color(0xFF241500),
    panel: Color(0xFF3A2300),
    border: Color(0xFFFFB000),
    primary: Color(0xFFFFB000),
    secondary: Color(0xFFE07A00),
    accent: Color(0xFFFFE08A),
    text: Color(0xFFFFE8C2),
    textDim: Color(0xFFB88A3E),
    cardFace: Color(0xFFF5D7A0),
    cardRed: Color(0xFFA33A00),
    cardBlack: Color(0xFF1A0F00),
    cardBackA: Color(0xFFFFB000),
    cardBackB: Color(0xFF7A4A00),
    scanlines: true,
  );

  /// Direction 5: under the waves. Calm blues with bright coral.
  static const ocean = SipPalette(
    id: 'ocean',
    name: 'Deep Sea',
    tagline: 'Midnight water, coral and teal',
    bg: Color(0xFF02121F),
    bgAlt: Color(0xFF062236),
    panel: Color(0xFF0B3350),
    border: Color(0xFF2EC4B6),
    primary: Color(0xFFFF6B6B),
    secondary: Color(0xFF2EC4B6),
    accent: Color(0xFFFFD166),
    text: Color(0xFFE8F7FF),
    textDim: Color(0xFF7FA8C2),
    cardFace: Color(0xFFF1FAFF),
    cardRed: Color(0xFFE63946),
    cardBlack: Color(0xFF0A1A2A),
    cardBackA: Color(0xFF2EC4B6),
    cardBackB: Color(0xFF0B5563),
    scanlines: false,
  );

  /// Direction 6: a retro sunset drive. Warm peach against purple sky.
  static const sunset = SipPalette(
    id: 'sunset',
    name: 'Vapor Sunset',
    tagline: 'Vaporwave dusk, peach and violet',
    bg: Color(0xFF1B0B2E),
    bgAlt: Color(0xFF2A1145),
    panel: Color(0xFF3D1A5C),
    border: Color(0xFFFF7EB6),
    primary: Color(0xFFFF7E5F),
    secondary: Color(0xFFB967FF),
    accent: Color(0xFFFEDA75),
    text: Color(0xFFFFF0F7),
    textDim: Color(0xFFC49BD8),
    cardFace: Color(0xFFFFF5E8),
    cardRed: Color(0xFFE5446D),
    cardBlack: Color(0xFF22102F),
    cardBackA: Color(0xFFFF7EB6),
    cardBackB: Color(0xFF6B2C91),
    scanlines: true,
  );

  /// Direction 7: deep in a volcano. Hot, loud and high contrast.
  static const lava = SipPalette(
    id: 'lava',
    name: 'Lava Forge',
    tagline: 'Molten orange on volcanic rock',
    bg: Color(0xFF120707),
    bgAlt: Color(0xFF1E0C0A),
    panel: Color(0xFF341512),
    border: Color(0xFFFF5A1F),
    primary: Color(0xFFFF3D00),
    secondary: Color(0xFFFFB627),
    accent: Color(0xFFFFF07A),
    text: Color(0xFFFFEDE0),
    textDim: Color(0xFFC08A75),
    cardFace: Color(0xFFFFF1E6),
    cardRed: Color(0xFFD1261B),
    cardBlack: Color(0xFF1A0B08),
    cardBackA: Color(0xFFFF5A1F),
    cardBackB: Color(0xFF7A1E0C),
    scanlines: false,
  );

  /// Direction 8: a frozen arcade. Cool, crisp and easy on the eyes.
  static const frost = SipPalette(
    id: 'frost',
    name: 'Frost Byte',
    tagline: 'Icy blues, mint and lavender',
    bg: Color(0xFF0B1426),
    bgAlt: Color(0xFF111E36),
    panel: Color(0xFF1A2D4F),
    border: Color(0xFF9AE6FF),
    primary: Color(0xFF6FD3FF),
    secondary: Color(0xFFC4B5FD),
    accent: Color(0xFF7CFFCB),
    text: Color(0xFFF0F6FF),
    textDim: Color(0xFF8EA4C8),
    cardFace: Color(0xFFF4F8FF),
    cardRed: Color(0xFFE0475B),
    cardBlack: Color(0xFF0E1A30),
    cardBackA: Color(0xFF6FD3FF),
    cardBackB: Color(0xFF24507A),
    scanlines: false,
  );

  static const all = [neon, tavern, pocket, amber, ocean, sunset, lava, frost];
}

/// Text styles. Titles use a chunky 8-bit font, body copy uses a taller
/// terminal font so longer rule text stays readable on a phone.
///
/// Other scripts: Cyrillic falls back to Pixelify Sans; Chinese, Japanese
/// and Korean use Fusion Pixel (cut down to the app's characters); Hindi and
/// Urdu use the phone's own fonts. The 8-bit title font only has Latin and
/// Cyrillic, and other scripts look tiny at its sizes, so for those languages
/// titles switch to the script's own font, bigger.
class PixelFonts {
  static String _lang = 'en';

  /// Fusion Pixel cut for each CJK language, so kanji/hanzi get the right
  /// regional glyph shapes.
  static const _cjk = {'zh': 'FusionPixel', 'ja': 'FusionPixelJa', 'ko': 'FusionPixelKo'};

  /// Languages whose titles don't use the 8-bit title font.
  static const _ownTitleFont = {'zh', 'ja', 'ko', 'hi', 'ur', 'vi'};

  /// Call when the app's language changes.
  static void useLanguage(String lang) => _lang = lang;

  static List<String> get _fallback => [
        'PixelifySans',
        ?_cjk[_lang],
        for (final f in _cjk.values)
          if (f != _cjk[_lang]) f,
      ];

  /// Extra line height for the current language. Devanagari and Nastaliq
  /// stack marks far above and below the line, so they need room to breathe.
  static double get _lineBoost => switch (_lang) {
        'ur' => 0.7,
        'hi' => 0.4,
        'vi' => 0.25,
        'zh' || 'ja' || 'ko' => 0.15,
        _ => 0,
      };

  static TextStyle title(Color color, {double size = 14}) {
    final own = _ownTitleFont.contains(_lang);
    return TextStyle(
      fontFamily: own ? (_cjk[_lang] ?? 'VT323') : 'PressStart2P',
      fontFamilyFallback: _fallback,
      fontSize: own ? size * 1.5 : size,
      color: color,
      height: 1.5 + _lineBoost,
      letterSpacing: own ? 0 : 0.5,
    );
  }

  /// The PARTY PARTY / YFT GAMING wordmarks: always the 8-bit font.
  static TextStyle logo(Color color, {double size = 14}) => TextStyle(
        fontFamily: 'PressStart2P',
        fontSize: size,
        color: color,
        height: 1.5,
        letterSpacing: 0.5,
      );

  static TextStyle body(Color color, {double size = 24}) => TextStyle(
        fontFamily: 'VT323',
        fontFamilyFallback: _fallback,
        fontSize: size,
        color: color,
        height: 1.1 + _lineBoost,
      );
}
