import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sip_quest/games/cards.dart';
import 'package:sip_quest/games/charades/charades_words.dart';
import 'package:sip_quest/games/dial/dial.dart';
import 'package:sip_quest/games/fishbowl/fishbowl.dart';
import 'package:sip_quest/games/hot_potato/hot_potato.dart';
import 'package:sip_quest/games/how_to_play.dart';
import 'package:sip_quest/games/imposter/imposter.dart';
import 'package:sip_quest/games/kings_cup/kings_cup_game.dart';
import 'package:sip_quest/games/mafia/mafia.dart';
import 'package:sip_quest/games/paranoia/paranoia_screen.dart';
import 'package:sip_quest/games/registry.dart';
import 'package:sip_quest/games/ride_the_bus/ride_the_bus.dart';
import 'package:sip_quest/games/unique_answer/question_bank.dart';
import 'package:sip_quest/l10n/l10n.dart';
import 'package:sip_quest/theme/palette.dart';

/// Every English string the app can show, from game content and from the
/// source code, so each language can be checked for gaps.
Set<String> englishKeys() {
  final keys = <String>{
    // Game content.
    for (final g in gameModes) ...[g.title, g.tagline],
    for (final h in howToPlay.values) ...[...h.steps, h.penalty],
    for (final r in defaultKingsRules.values) ...[r.title, r.description],
    for (final r in MafiaRole.values) ...[r.title, r.goal],
    for (final p in SipPalette.all) ...[p.name, p.tagline],
    for (final s in Suit.values) s.label,
    for (final r in [1, 11, 12, 13]) PlayingCard(r, Suit.spades).rankName,
    for (final r in FishbowlRound.values) ...[r.title, r.rule],
    'Team A',
    'Team B',
    for (final e in charadesWords.entries) ...[e.key, ...e.value],
    for (final e in imposterWords.entries) ...[e.key, ...e.value],
    for (final s in spectrums) ...[s.left, s.right],
    ...hotPotatoCategories,
    ...paranoiaPrompts,
    for (final d in Difficulty.values) d.name,
    for (final g in BusGuess.values) g.name,
    'Red', 'Black', 'Higher', 'Lower', 'Inside', 'Outside',
  };

  // One of a Kind prompts, categories and letter templates.
  final bank = jsonDecode(File('assets/data/unique_answer_prompts.json').readAsStringSync()) as Map;
  for (final c in bank['categories'] as List) {
    keys.add('${c['name']}');
  }
  for (final p in bank['prompts'] as List) {
    keys.add('${p['text']}');
  }
  for (final t in bank['letter_templates'] as List? ?? const []) {
    keys.add('${t['template']}');
  }
  keys.add('Name something in this room');

  // Strings in the code: anything passed to tr(), and the labels, titles and
  // captions that widgets translate themselves.
  final literal = RegExp(r''''((?:[^'\\]|\\.)*)'|"((?:[^"\\]|\\.)*)"''');
  final translatedArg = RegExp(
    r'\b(?:label|title|hint|tooltip|to|hintText):|DemoCaption\(|DemoBubble\(|_label\(|_Section\(|_hint\(|\btr\(\s*context,|\btrIn\(',
  );
  final words = RegExp('[A-Za-z]{2,}');
  for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
    if (!f.path.endsWith('.dart') || f.path.contains('/l10n/')) continue;
    final src = f.readAsStringSync();
    final isDemo = f.path.endsWith('demos.dart');
    for (final m in translatedArg.allMatches(src)) {
      // Look at the rest of the statement: up to the end of this call.
      var depth = 0;
      var end = m.end;
      while (end < src.length) {
        final ch = src[end];
        // Step over string literals so commas and brackets inside them don't count.
        if (ch == "'" || ch == '"') {
          end++;
          while (end < src.length && src[end] != ch) {
            if (src[end] == r'\') end++;
            end++;
          }
          end++;
          continue;
        }
        if (ch == '(' || ch == '[' || ch == '{') depth++;
        if (ch == ')' || ch == ']' || ch == '}') {
          if (depth == 0) break;
          depth--;
        }
        if (ch == ',' && depth == 0 && !src.substring(m.start, m.end).contains('(')) break;
        if (ch == ';') break;
        end++;
      }
      _collect(src.substring(m.end, end), literal, words, keys);
    }
    if (isDemo) {
      // Demo word lists are shown through DemoBubble / DemoCaption.
      for (final l in RegExp(r"const \w+ = \[([^\]]*)\]").allMatches(src)) {
        _collect(l.group(1)!, literal, words, keys);
      }
    }
  }
  return keys;
}

void _collect(String code, RegExp literal, RegExp words, Set<String> keys) {
  for (final lit in literal.allMatches(code)) {
    final raw = lit.group(1) ?? lit.group(2)!;
    // Map keys of the args ({'name': ...}) and interpolated code aren't text.
    // (A literal before ':' in `a ? 'x' : 'y'` is text, so check what precedes.)
    final after = code.substring(lit.end).trimLeft();
    final before = code.substring(0, lit.start).trimRight();
    if (after.startsWith(':') && (before.endsWith('{') || before.endsWith(','))) continue;
    if (raw.contains(r'$') || !words.hasMatch(raw)) continue;
    if (raw.startsWith('package:') || raw.endsWith('.dart')) continue;
    keys.add(raw.replaceAll(r"\'", "'").replaceAll(r'\"', '"').replaceAll(r'\n', '\n'));
  }
}

/// Things that are the same in every language.
const _untranslated = {'PARTY PARTY', 'YFT GAMING', 'Party Party', 'English', 'Español', 'Français', 'Deutsch', 'Português'};

Set<String> _placeholders(String s) => {for (final m in RegExp(r'\{(\w+)\}').allMatches(s)) m.group(1)!};

void main() {
  final keys = englishKeys().difference(_untranslated);

  test('the key scan finds the app text', () {
    expect(keys, containsAll(['Start race', 'Hot Seat', 'Who is the worst driver here?', 'NAME A FRUIT']));
    expect(keys.length, greaterThan(1000));
  });

  for (final lang in translations.keys) {
    test('$lang has every string, with the same placeholders', () {
      final map = translations[lang]!;
      final missing = [for (final k in keys) if (!map.containsKey(k)) k]..sort();
      if (missing.isNotEmpty) {
        File('build/l10n_missing_$lang.json').createSync(recursive: true);
        File('build/l10n_missing_$lang.json').writeAsStringSync(const JsonEncoder.withIndent(' ').convert(missing));
      }
      expect(missing, isEmpty, reason: '${missing.length} missing; see build/l10n_missing_$lang.json');
      for (final e in map.entries) {
        expect(_placeholders(e.value), _placeholders(e.key), reason: '$lang: "${e.key}"');
        // Letter templates keep the {L} slot too.
        expect(e.value.contains('{L}'), e.key.contains('{L}'), reason: '$lang: "${e.key}"');
      }
    });
  }

  test('translations fill placeholders', () {
    expect(trIn('en', '{name} takes a penalty', {'name': 'Sam'}), 'Sam takes a penalty');
    expect(trIn('xx', 'Untranslated'), 'Untranslated');
  });
}
