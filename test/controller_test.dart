import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:scribbled_todos/logic/activities.dart';
import 'package:scribbled_todos/logic/engine.dart';
import 'package:scribbled_todos/model/app_data.dart';

import 'helpers.dart';

void main() {
  DateTime at(int h, [int m = 0]) => DateTime(2027, 1, 5, h, m);

  test('the whole dinner chain, by shop', () {
    final r = Rig(at(17, 40));
    expect(r.c.prompt!.id, 'q_leftovers');
    r.tap('no');
    expect(r.c.prompt!.id, 'q_protein');
    r.tap('no');
    expect(r.c.prompt!.id, 'q_plan');
    r.tap('shop');
    expect(r.c.prompt!.id, 'shop');
    r.tap('doing');
    r.wait(const Duration(minutes: 25));
    r.c.finishActive();
    expect(r.c.data.log.last.minutes, 25);
    expect(r.c.prompt!.id, 'cook');
    r.tap('doing');
    r.wait(const Duration(minutes: 40));
    r.c.finishActive();
    expect(r.c.data.dinner.eaten, isTrue);
    expect(r.c.coins, 30);
  });

  test('getting the protein out goes straight there', () {
    final r = Rig(at(15));
    expect(r.c.prompt!.id, 'q_protein');
    r.tap('getting');
    expect(r.c.prompt!.id, 'protein');
    r.tap('done');
    expect(r.c.data.dinner.protein, isTrue);
  });

  test('dinner starts again the next day', () {
    final r = Rig(at(17, 40));
    r.tap('sorted');
    expect(r.c.data.dinner.eaten, isTrue);
    r.now = r.now.add(const Duration(days: 1));
    r.c.open();
    expect(r.c.prompt!.id, 'q_leftovers');
  });

  test('washing: machine, ding, hang, dry, fold', () {
    final d = AppData();
    for (final a in activities.where((a) => a.gap != null && a.id != 'wash')) {
      done(d, a.id, at(9));
    }
    final r = Rig(at(9), data: d);
    expect(r.c.prompt!.id, 'wash');
    r.tap('done');
    expect(r.c.prompt!.id, 'q_where');
    r.tap('running');
    expect(r.c.reminders().single.at, at(10));
    r.wait(const Duration(minutes: 61));
    expect(r.c.prompt!.id, 'wash_hang');
    r.tap('done');
    expect(r.c.reminders(), isEmpty);
    expect(r.c.data.washing.step, LaundryStep.drying);
    r.wait(const Duration(hours: 4));
    r.c.data.snoozed['q_protein'] = at(23);
    r.wait(const Duration(minutes: 31));
    expect(r.c.prompt!.id, 'wash_fold');
    r.tap('done');
    expect(r.c.data.washing.step, LaundryStep.idle);
  });

  test("undo and wasn't me put everything back", () {
    final r = Rig(at(17, 40));
    r.tap('no');
    r.tap('yes');
    expect(r.c.prompt!.id, 'cook');
    final before = jsonEncode(r.c.data.toJson()..remove('state'));
    r.tap('done');
    expect(r.c.coins, 20);
    r.c.notMe();
    expect(r.c.coins, 0);
    expect(r.c.data.dinner.eaten, isTrue);
    expect(r.c.data.log.single.byMe, isFalse);
    expect(r.c.canSayNotMe, isFalse);
    r.c.undo();
    expect(r.c.data.dinner.eaten, isFalse);
    expect(jsonEncode(r.c.data.toJson()..remove('state')), before);
  });

  test('a forgotten timer is asked about once, with a sensible guess', () {
    final r = Rig(at(9));
    final minutes = r.c.prompt!.minutes;
    r.tap('doing');
    r.wait(const Duration(hours: 5));
    expect(r.c.prompt!.id, 'q_forgot');
    r.tap('still');
    r.wait(const Duration(minutes: 10));
    expect(r.c.prompt, isNull);
    r.wait(const Duration(hours: 1));
    r.tap('finished');
    expect(r.c.data.log.single.minutes, minutes);
  });

  test('first time already done asks when, and is not nagged again', () {
    final d = AppData();
    for (final a in activities.where(
      (a) => a.gap != null && a.id != 'vacuum',
    )) {
      done(d, a.id, at(9));
    }
    final r = Rig(at(9), data: d);
    expect(r.c.prompt!.id, 'vacuum');
    r.tap('done');
    expect(r.c.prompt!.id, 'q_when');
    r.tap('3');
    expect(r.c.coins, 0);
    expect(r.c.prompt?.id, isNot('vacuum'));
  });

  test('coming back after a while is a welcome, not a telling off', () {
    final r = Rig(at(9));
    r.now = at(9).add(const Duration(days: 10));
    r.c.open();
    expect(r.c.chat.first.text, contains('elcome back'));
  });

  test('hand stories are all different until they run out', () {
    final r = Rig(at(9));
    final n = r.c.voice.handStories.length;
    for (var i = 0; i < n; i++) {
      r.c.tellHandStory();
    }
    expect(r.c.data.handStories, hasLength(n));
  });

  test('every line exists at every level, with nothing left unfilled', () {
    final lines = pipLines();
    const allowed = {
      'wash.late': {'days'},
      'sheets.late': {'days'},
      't_film': {'video'},
      't_edit': {'video'},
      't_post': {'video'},
      'done': {'coins'},
      'bought': {'reward'},
      'done_combo': {'coins'},
      'got_time': {'minutes'},
      'empty_time': {'minutes'},
      'q_forgot': {'title', 'minutes'},
    };
    for (final a in activities) {
      expect(lines, contains(a.id));
    }
    for (final e in lines.entries) {
      if (e.key == 'hand_stories') continue;
      for (final level in Cheek.values) {
        final list = (e.value as Map)[level.name] as List;
        expect(list, isNotEmpty, reason: e.key);
        for (final l in list) {
          for (final m in RegExp(r'\{(\w+)\}').allMatches(l as String)) {
            expect(allowed[e.key] ?? const {}, contains(m[1]), reason: l);
          }
        }
      }
    }
  });

  test('the prompt never repeats something you just turned down', () {
    final r = Rig(at(11));
    for (var i = 0; i < 6; i++) {
      final id = r.c.prompt!.id;
      if (r.c.prompt!.isQuestion) break;
      r.tap(i.isEven ? 'else' : 'later');
      expect(r.c.prompt?.id, isNot(id));
      expect(suggestionOptions, hasLength(4));
    }
  });
}
