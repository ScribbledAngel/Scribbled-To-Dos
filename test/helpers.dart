import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:scribbled_todos/controller.dart';
import 'package:scribbled_todos/logic/voice.dart';
import 'package:scribbled_todos/model/app_data.dart';

Map<String, dynamic> pipLines() =>
    jsonDecode(File('assets/pip_lines.json').readAsStringSync())
        as Map<String, dynamic>;

/// A controller whose clock only moves when told to.
class Rig {
  Rig(this.now, {AppData? data, int seed = 1}) {
    c = PipController(
      data: data ?? AppData(),
      voice: PipVoice(pipLines(), Random(seed)),
      clock: () => now,
      random: Random(seed),
    )..open();
  }

  DateTime now;
  late final PipController c;

  void wait(Duration d) {
    now = now.add(d);
    c.tick();
  }

  void tap(String id) =>
      c.answer(c.prompt!.options.firstWhere((o) => o.id == id));
}

LogEntry done(AppData d, String id, DateTime at, {int coins = 0}) {
  final e = LogEntry(
    id: d.takeId(),
    activityId: id,
    label: id,
    at: at,
    coins: coins,
  );
  d.log.add(e);
  return e;
}
