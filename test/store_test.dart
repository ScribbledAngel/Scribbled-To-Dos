import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scribbled_todos/data/store.dart';
import 'package:scribbled_todos/logic/actions.dart';
import 'package:scribbled_todos/logic/drinks.dart';
import 'package:scribbled_todos/model/app_data.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  final t = DateTime(2027, 1, 5, 9);
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('pip_test'));
  tearDown(() => dir.deleteSync(recursive: true));
  Future<Store> open() => Store.open(
    factory: databaseFactoryFfiNoIsolate,
    path: '${dir.path}/pip.db',
  );
  String j(AppData d) => jsonEncode(d.toJson());

  AppData sample() {
    final d = AppData();
    addIdeaEntry(d, 'Beans', t);
    complete(d, 'wash', t);
    haveDrink(d, DrinkKind.coffee, t);
    setNextPool(d, t, coffees: 6, cans: 2);
    d.shopping.add(ShopItem('Eggs'));
    d.snoozed['mop'] = t;
    return d;
  }

  test('starts empty, then survives a restart', () async {
    var s = await open();
    expect(await s.load(), isNull);
    final d = sample();
    await s.save(d);
    await s.close();
    s = await open();
    expect(j((await s.load())!), j(d));
    await s.close();
  });

  test('undone entries go, new ones stay, even with saves queued up', () async {
    final s = await open();
    final d = sample();
    final a = s.save(d);
    final gone = d.log.removeLast();
    final b = s.save(d);
    complete(d, 'vacuum', t);
    await Future.wait([a, b, s.save(d)]);
    final back = (await s.load())!;
    expect(j(back), j(d));
    expect(back.log.map((e) => e.id), isNot(contains(gone.id)));
    await s.close();
  });

  test('loading a backup replaces everything, clashing ids included', () async {
    final s = await open();
    await s.save(sample());
    final other = AppData();
    complete(other, 'mop', t);
    await s.save(other, replace: true);
    expect(j((await s.load())!), j(other));
    await s.close();
  });

  test('bad backups are refused', () {
    for (final bad in [
      <String, dynamic>{},
      {'app': 'other'},
      {
        'app': 'scribbled-todos',
        'version': 99,
        'state': {},
        'log': [],
        'drinks': [],
      },
      {'app': 'scribbled-todos', 'version': 1},
      {
        'app': 'scribbled-todos',
        'version': 1,
        'state': {},
        'log': [{}],
        'drinks': [],
      },
    ]) {
      expect(() => AppData.fromJson(bad), throwsFormatException);
    }
  });
}
