import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../model/app_data.dart';

/// Keeps [AppData] in SQLite on the phone. The log and drinks are stored a row
/// each, so a tap doesn't rewrite your whole history.
class Store {
  Store._(this._db);

  final Database _db;
  Set<int> _log = {}, _drinks = {};
  Future<void> _queue = Future.value();

  static Future<Store> open({DatabaseFactory? factory, String? path}) async {
    final f = factory ?? databaseFactory;
    final db = await f.openDatabase(
      path ?? p.join(await f.getDatabasesPath(), 'pip.db'),
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE kv (k TEXT PRIMARY KEY, v TEXT NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE log (id INTEGER PRIMARY KEY, v TEXT NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE drinks (id INTEGER PRIMARY KEY, v TEXT NOT NULL)',
          );
        },
      ),
    );
    return Store._(db);
  }

  /// Null on first run.
  Future<AppData?> load() async {
    final kv = await _db.query('kv', where: "k = 'state'");
    if (kv.isEmpty) return null;
    Future<List<T>> rows<T>(
      String t,
      T Function(Map<String, dynamic>) f,
    ) async => [
      for (final r in await _db.query(t, orderBy: 'id'))
        f(jsonDecode(r['v'] as String) as Map<String, dynamic>),
    ];
    final data = AppData.fromParts(
      jsonDecode(kv.first['v'] as String) as Map<String, dynamic>,
      await rows('log', LogEntry.fromJson),
      await rows('drinks', DrinkEntry.fromJson),
    );
    _log = {for (final e in data.log) e.id};
    _drinks = {for (final e in data.drinks) e.id};
    return data;
  }

  /// Saves run one after another. [replace] rewrites everything (for imports).
  Future<void> save(AppData d, {bool replace = false}) {
    // Taken now, so later changes can't leak into this save.
    final state = jsonEncode(d.stateToJson());
    final log = {for (final e in d.log) e.id: e};
    final drinks = {for (final e in d.drinks) e.id: e};

    final job = _queue.then(
      (_) => _db.transaction((tx) async {
        if (replace) {
          await tx.delete('log');
          await tx.delete('drinks');
        }
        await tx.insert('kv', {
          'k': 'state',
          'v': state,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        await _sync(
          tx,
          'log',
          replace ? const {} : _log,
          log,
          (e) => e.toJson(),
        );
        await _sync(
          tx,
          'drinks',
          replace ? const {} : _drinks,
          drinks,
          (e) => e.toJson(),
        );
      }),
    );
    // Only remember rows as saved once they are.
    final tracked = job.then((_) {
      _log = log.keys.toSet();
      _drinks = drinks.keys.toSet();
    });
    _queue = tracked.catchError((_) {});
    return tracked;
  }

  Future<void> _sync<T>(
    Transaction tx,
    String table,
    Set<int> had,
    Map<int, T> now,
    Map<String, dynamic> Function(T) json,
  ) async {
    for (final id in had) {
      if (!now.containsKey(id)) {
        await tx.delete(table, where: 'id = ?', whereArgs: [id]);
      }
    }
    for (final e in now.entries) {
      if (!had.contains(e.key)) {
        await tx.insert(table, {'id': e.key, 'v': jsonEncode(json(e.value))});
      }
    }
  }

  Future<void> close() async {
    await _queue;
    await _db.close();
  }
}
