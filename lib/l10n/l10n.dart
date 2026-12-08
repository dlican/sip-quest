import 'package:flutter/widgets.dart';

import '../app_state.dart';
import '../games/cards.dart';
import 'de.dart';
import 'es.dart';
import 'fr.dart';
import 'pt.dart';

/// Languages the app speaks. English is the source text in the code; every
/// other language maps that exact English text to its translation.
const supportedLanguages = ['en', 'es', 'fr', 'de', 'pt'];

/// Each language's name, written in that language.
const languageNames = {
  'en': 'English',
  'es': 'Español',
  'fr': 'Français',
  'de': 'Deutsch',
  'pt': 'Português',
};

const Map<String, Map<String, String>> translations = {
  'es': es,
  'fr': fr,
  'de': de,
  'pt': pt,
};

/// [english] in [lang], with `{name}` placeholders filled from [args].
/// Anything without a translation (like a rule the players wrote) stays as is.
String trIn(String lang, String english, [Map<String, Object?> args = const {}]) {
  var s = translations[lang]?[english] ?? english;
  args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
  return s;
}

/// [english] in the app's current language. See [trIn].
String tr(BuildContext context, String english, [Map<String, Object?> args = const {}]) =>
    trIn(context.lang, english, args);

/// The best supported language for the phone's language settings.
String deviceLanguage(List<Locale> locales) {
  for (final l in locales) {
    if (supportedLanguages.contains(l.languageCode)) return l.languageCode;
  }
  return 'en';
}

extension LangContext on BuildContext {
  /// The language the app is showing right now.
  String get lang => AppScope.of(this).language;
}

/// "Ace of Spades" in the current language.
String cardName(BuildContext context, PlayingCard c) =>
    tr(context, '{rank} of {suit}', {'rank': tr(context, c.rankName), 'suit': tr(context, c.suit.label)});
