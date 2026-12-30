import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:scribbled_todos/logic/drinks.dart';
import 'package:scribbled_todos/model/app_data.dart';

import 'helpers.dart';

/// Weeks of random tapping, checking after every tap that nothing broke.
void randomWeeks(int seed) {
  final rnd = Random(seed);
  final r = Rig(DateTime(2027, 1, 4, 7), seed: seed);
  final c = r.c;
  for (var i = 0; i < 1500; i++) {
    final roll = rnd.nextInt(24);
    if (roll == 0) {
      c.setPlace(Place.values[rnd.nextInt(3)]);
    } else if (roll == 1) {
      c.drink(DrinkKind.values[rnd.nextInt(2)]);
    } else if (roll == 2) {
      rnd.nextBool()
          ? c.setEnergy(Energy.values[rnd.nextInt(3)])
          : c.toggleBrainFull();
    } else if (roll == 3) {
      c.setFreeTime([null, 5, 20][rnd.nextInt(3)]);
    } else if (roll == 4) {
      c.undo();
    } else if (roll == 5) {
      c.notMe();
    } else if (roll == 6) {
      c.addIdea('idea $i');
    } else if (roll == 7) {
      c.buy(c.data.rewards[rnd.nextInt(5)]);
      c.tellHandStory();
    } else if (c.prompt != null) {
      final o = c.prompt!.options;
      c.answer(o[rnd.nextInt(o.length)]);
    } else if (c.data.active != null) {
      rnd.nextInt(5) == 0 ? c.stopActive() : c.finishActive();
    }
    r.wait(Duration(minutes: rnd.nextInt(50)));

    expect(c.coins, greaterThanOrEqualTo(0));
    for (final k in DrinkKind.values) {
      expect(
        c.data.drinks
            .where(
              (d) =>
                  d.kind == k &&
                  !d.anyway &&
                  !d.at.isBefore(
                    DateTime(
                      r.now.year,
                      r.now.month,
                      r.now.day - r.now.weekday + 1,
                    ),
                  ),
            )
            .length,
        lessThanOrEqualTo(poolFor(c.data, r.now).of(k)),
      );
    }
    final p = c.prompt;
    if (p != null) {
      expect(p.options, isNotEmpty);
      expect(c.chat.last.isPrompt, isTrue);
      expect(c.chat.last.text, isNotEmpty);
      expect(c.chat.last.text, isNot(contains('{')));
    }
    expect(p != null && c.data.active != null && p.id != 'q_forgot', isFalse);
  }
  final ids = c.data.log.map((e) => e.id).toList();
  expect(ids.toSet().length, ids.length);
  expect(jsonEncode(c.data.copy().toJson()), jsonEncode(c.data.toJson()));
}
