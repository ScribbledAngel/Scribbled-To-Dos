import 'dart:convert';

enum Place { home, out, work }

enum Cheek { polite, cheeky, gordon }

enum DrinkKind { coffee, can }

enum Energy { low, okay, high }

/// The parts of life Pip knows about. Any of them can be switched off.
enum Area {
  home('Home'),
  mochi('Mochi'),
  garden('Garden'),
  creative('Creative projects'),
  wellbeing('Wellbeing');

  const Area(this.label);
  final String label;
}

/// idle -> running (in the machine) -> drying -> idle
enum LaundryStep { idle, running, drying }

/// idea -> filmed -> banked (edited, ready to go) -> posted
enum VideoStage { idea, filmed, banked, posted }

T _enum<T extends Enum>(List<T> values, Object? name, T fallback) =>
    values.firstWhere((v) => v.name == name, orElse: () => fallback);

DateTime? _date(Object? s) => s == null ? null : DateTime.parse(s as String);

/// Something that happened. Coins earned live here, so the balance can always
/// be worked out from scratch.
class LogEntry {
  LogEntry({
    required this.id,
    required this.activityId,
    required this.label,
    required this.at,
    this.minutes = 0,
    this.coins = 0,
    this.byMe = true,
  });

  final int id;
  final String activityId;
  final String label;
  final DateTime at;
  final int minutes;
  final int coins;
  final bool byMe;

  Map<String, dynamic> toJson() => {
    'id': id,
    'activity': activityId,
    'label': label,
    'at': at.toIso8601String(),
    'minutes': minutes,
    'coins': coins,
    'byMe': byMe,
  };

  factory LogEntry.fromJson(Map<String, dynamic> j) => LogEntry(
    id: j['id'] as int,
    activityId: j['activity'] as String,
    label: j['label'] as String,
    at: DateTime.parse(j['at'] as String),
    minutes: j['minutes'] as int? ?? 0,
    coins: j['coins'] as int? ?? 0,
    byMe: j['byMe'] as bool? ?? true,
  );
}

class DrinkEntry {
  DrinkEntry({
    required this.id,
    required this.kind,
    required this.at,
    required this.cost,
    required this.anyway,
  });

  final int id;
  final DrinkKind kind;
  final DateTime at;
  final int cost;

  /// Had without the coins, or after the pool ran out. Costs nothing.
  final bool anyway;

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'at': at.toIso8601String(),
    'cost': cost,
    'anyway': anyway,
  };

  factory DrinkEntry.fromJson(Map<String, dynamic> j) => DrinkEntry(
    id: j['id'] as int,
    kind: DrinkKind.values.byName(j['kind'] as String),
    at: DateTime.parse(j['at'] as String),
    cost: j['cost'] as int? ?? 0,
    anyway: j['anyway'] as bool? ?? false,
  );
}

/// Something nice to spend coins on. You make these up yourself.
class Reward {
  Reward({required this.name, required this.price});

  final String name;
  final int price;

  Map<String, dynamic> toJson() => {'name': name, 'price': price};

  factory Reward.fromJson(Map<String, dynamic> j) =>
      Reward(name: j['name'] as String, price: j['price'] as int);

  static List<Reward> starters() => [
    Reward(name: 'Guilt-free hobby time', price: 40),
    Reward(name: 'Movie night', price: 80),
    Reward(name: 'New plant', price: 100),
    Reward(name: '3D printing treat', price: 100),
    Reward(name: 'A proper adventure', price: 200),
  ];
}

class Purchase {
  Purchase({
    required this.id,
    required this.name,
    required this.at,
    required this.cost,
  });

  final int id;
  final String name;
  final DateTime at;
  final int cost;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'at': at.toIso8601String(),
    'cost': cost,
  };

  factory Purchase.fromJson(Map<String, dynamic> j) => Purchase(
    id: j['id'] as int,
    name: j['name'] as String,
    at: DateTime.parse(j['at'] as String),
    cost: j['cost'] as int,
  );
}

/// The weekly pool, from a given Monday onwards.
class Pool {
  const Pool({required this.from, required this.coffees, required this.cans});

  final DateTime from;
  final int coffees;
  final int cans;

  int of(DrinkKind kind) => kind == DrinkKind.coffee ? coffees : cans;

  Map<String, dynamic> toJson() => {
    'from': from.toIso8601String(),
    'coffees': coffees,
    'cans': cans,
  };

  factory Pool.fromJson(Map<String, dynamic> j) => Pool(
    from: DateTime.parse(j['from'] as String),
    coffees: j['coffees'] as int,
    cans: j['cans'] as int,
  );
}

class Laundry {
  Laundry({this.step = LaundryStep.idle, this.since});

  LaundryStep step;

  /// Running: when the machine finishes. Drying: when it was hung up.
  DateTime? since;

  Map<String, dynamic> toJson() => {
    'step': step.name,
    'since': since?.toIso8601String(),
  };

  factory Laundry.fromJson(Map<String, dynamic>? j) => Laundry(
    step: _enum(LaundryStep.values, j?['step'], LaundryStep.idle),
    since: _date(j?['since']),
  );
}

/// Tonight's dinner. A new one starts each day at 4am.
class Dinner {
  Dinner({
    required this.day,
    this.leftovers,
    this.protein,
    this.plan,
    this.eaten = false,
    this.dishesDone = false,
  });

  final String day;
  bool? leftovers;

  /// true: it's out (or bought). false: there isn't any out.
  bool? protein;

  /// 'shop' or 'pantry', once chosen.
  String? plan;
  bool eaten;
  bool dishesDone;

  bool get started => leftovers != null || protein != null || eaten;

  Map<String, dynamic> toJson() => {
    'day': day,
    'leftovers': leftovers,
    'protein': protein,
    'plan': plan,
    'eaten': eaten,
    'dishesDone': dishesDone,
  };

  factory Dinner.fromJson(Map<String, dynamic>? j) => Dinner(
    day: j?['day'] as String? ?? '',
    leftovers: j?['leftovers'] as bool?,
    protein: j?['protein'] as bool?,
    plan: j?['plan'] as String?,
    eaten: j?['eaten'] as bool? ?? false,
    dishesDone: j?['dishesDone'] as bool? ?? false,
  );
}

class Video {
  Video({required this.id, required this.title, this.stage = VideoStage.idea});

  final int id;
  String title;
  VideoStage stage;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'stage': stage.name,
  };

  factory Video.fromJson(Map<String, dynamic> j) => Video(
    id: j['id'] as int,
    title: j['title'] as String,
    stage: _enum(VideoStage.values, j['stage'], VideoStage.idea),
  );
}

class ShopItem {
  ShopItem(this.name, {this.got = false});

  final String name;
  bool got;

  Map<String, dynamic> toJson() => {'name': name, 'got': got};

  factory ShopItem.fromJson(Map<String, dynamic> j) =>
      ShopItem(j['name'] as String, got: j['got'] as bool? ?? false);
}

/// The one thing you've said you're doing.
class ActiveTask {
  ActiveTask({
    required this.activityId,
    required this.title,
    required this.startedAt,
    required this.minutes,
    this.videoId,
  });

  final String activityId;
  final String title;
  DateTime startedAt;
  final int minutes;
  final int? videoId;

  Map<String, dynamic> toJson() => {
    'activity': activityId,
    'title': title,
    'startedAt': startedAt.toIso8601String(),
    'minutes': minutes,
    'videoId': videoId,
  };

  static ActiveTask? fromJson(Map<String, dynamic>? j) => j == null
      ? null
      : ActiveTask(
          activityId: j['activity'] as String,
          title: j['title'] as String,
          startedAt: DateTime.parse(j['startedAt'] as String),
          minutes: j['minutes'] as int,
          videoId: j['videoId'] as int?,
        );
}

class PanTimer {
  PanTimer({required this.id, required this.label, required this.endsAt});

  final int id;
  final String label;
  final DateTime endsAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'endsAt': endsAt.toIso8601String(),
  };

  factory PanTimer.fromJson(Map<String, dynamic> j) => PanTimer(
    id: j['id'] as int,
    label: j['label'] as String,
    endsAt: DateTime.parse(j['endsAt'] as String),
  );
}

class Settings {
  Settings({
    this.cheek = Cheek.cheeky,
    this.firstCoffeeFree = true,
    this.cutOffHour = 14,
    this.washMinutes = 60,
    this.videoTarget = 24,
    this.southern = true,
  });

  Cheek cheek;
  bool firstCoffeeFree;
  int cutOffHour;
  int washMinutes;
  int videoTarget;
  bool southern;

  Map<String, dynamic> toJson() => {
    'cheek': cheek.name,
    'firstCoffeeFree': firstCoffeeFree,
    'cutOffHour': cutOffHour,
    'washMinutes': washMinutes,
    'videoTarget': videoTarget,
    'southern': southern,
  };

  factory Settings.fromJson(Map<String, dynamic>? j) => Settings(
    cheek: _enum(Cheek.values, j?['cheek'], Cheek.cheeky),
    firstCoffeeFree: j?['firstCoffeeFree'] as bool? ?? true,
    cutOffHour: j?['cutOffHour'] as int? ?? 14,
    washMinutes: j?['washMinutes'] as int? ?? 60,
    videoTarget: j?['videoTarget'] as int? ?? 24,
    southern: j?['southern'] as bool? ?? true,
  );
}

/// Everything the app remembers.
class AppData {
  AppData();

  static const version = 1;

  int nextId = 1;
  Place place = Place.home;

  /// How you said you were. Both wear off at [feelingUntil].
  Energy energy = Energy.okay;
  bool brainFull = false;
  DateTime? feelingUntil;
  DateTime? lastSeen;
  Settings settings = Settings();
  List<Pool> pools = [];
  Laundry washing = Laundry();
  Laundry sheets = Laundry();
  Dinner dinner = Dinner(day: '');
  ActiveTask? active;
  List<PanTimer> timers = [];
  List<Video> videos = [];
  bool videosSeeded = false;
  List<ShopItem> shopping = [];
  Map<String, DateTime> snoozed = {};

  /// Your real rhythm, in days, learned from what you do.
  Map<String, double> gaps = {};
  Set<String> switchedOff = {};
  Set<Area> areasOff = {};
  List<Reward> rewards = Reward.starters();
  List<Purchase> purchases = [];
  Set<int> handStories = {};
  List<LogEntry> log = [];
  List<DrinkEntry> drinks = [];

  int takeId() => nextId++;

  /// Everything except the log and drinks, which are stored row by row.
  Map<String, dynamic> stateToJson() => {
    'nextId': nextId,
    'place': place.name,
    'energy': energy.name,
    'brainFull': brainFull,
    'feelingUntil': feelingUntil?.toIso8601String(),
    'lastSeen': lastSeen?.toIso8601String(),
    'settings': settings.toJson(),
    'pools': [for (final p in pools) p.toJson()],
    'washing': washing.toJson(),
    'sheets': sheets.toJson(),
    'dinner': dinner.toJson(),
    'active': active?.toJson(),
    'timers': [for (final t in timers) t.toJson()],
    'videos': [for (final v in videos) v.toJson()],
    'videosSeeded': videosSeeded,
    'shopping': [for (final s in shopping) s.toJson()],
    'snoozed': snoozed.map((k, v) => MapEntry(k, v.toIso8601String())),
    'gaps': gaps,
    'switchedOff': switchedOff.toList(),
    'areasOff': [for (final a in areasOff) a.name],
    'rewards': [for (final r in rewards) r.toJson()],
    'purchases': [for (final p in purchases) p.toJson()],
    'handStories': handStories.toList(),
  };

  Map<String, dynamic> toJson() => {
    'app': 'scribbled-todos',
    'version': version,
    'state': stateToJson(),
    'log': [for (final e in log) e.toJson()],
    'drinks': [for (final d in drinks) d.toJson()],
  };

  factory AppData.fromParts(
    Map<String, dynamic> s,
    List<LogEntry> log,
    List<DrinkEntry> drinks,
  ) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) => [
      for (final e in s[key] as List? ?? const []) f(e as Map<String, dynamic>),
    ];
    final d = AppData()
      ..place = _enum(Place.values, s['place'], Place.home)
      ..energy = _enum(Energy.values, s['energy'], Energy.okay)
      ..brainFull = s['brainFull'] as bool? ?? false
      ..feelingUntil = _date(s['feelingUntil'])
      ..lastSeen = _date(s['lastSeen'])
      ..settings = Settings.fromJson(s['settings'] as Map<String, dynamic>?)
      ..pools = list('pools', Pool.fromJson)
      ..washing = Laundry.fromJson(s['washing'] as Map<String, dynamic>?)
      ..sheets = Laundry.fromJson(s['sheets'] as Map<String, dynamic>?)
      ..dinner = Dinner.fromJson(s['dinner'] as Map<String, dynamic>?)
      ..active = ActiveTask.fromJson(s['active'] as Map<String, dynamic>?)
      ..timers = list('timers', PanTimer.fromJson)
      ..videos = list('videos', Video.fromJson)
      ..videosSeeded = s['videosSeeded'] as bool? ?? false
      ..shopping = list('shopping', ShopItem.fromJson)
      ..snoozed = {
        for (final e in (s['snoozed'] as Map? ?? const {}).entries)
          e.key as String: DateTime.parse(e.value as String),
      }
      ..gaps = {
        for (final e in (s['gaps'] as Map? ?? const {}).entries)
          e.key as String: (e.value as num).toDouble(),
      }
      ..switchedOff = {
        ...(s['switchedOff'] as List? ?? const []).cast<String>(),
      }
      ..areasOff = {
        for (final a in Area.values)
          if ((s['areasOff'] as List? ?? const []).contains(a.name)) a,
      }
      ..rewards = s['rewards'] == null
          ? Reward.starters()
          : list('rewards', Reward.fromJson)
      ..purchases = list('purchases', Purchase.fromJson)
      ..handStories = {...(s['handStories'] as List? ?? const []).cast<int>()}
      ..log = log
      ..drinks = drinks;
    // Never hand out an id that's already in use, whatever the file says.
    var top = (s['nextId'] as int? ?? 1) - 1;
    for (final id in [
      ...log.map((e) => e.id),
      ...drinks.map((e) => e.id),
      ...d.videos.map((e) => e.id),
      ...d.timers.map((e) => e.id),
      ...d.purchases.map((e) => e.id),
    ]) {
      if (id > top) top = id;
    }
    d.nextId = top + 1;
    return d;
  }

  /// Reads a backup. Throws [FormatException] if it isn't one of ours.
  factory AppData.fromJson(Map<String, dynamic> j) {
    if (j['app'] != 'scribbled-todos') {
      throw const FormatException("That isn't a Pip backup.");
    }
    if ((j['version'] as int? ?? 0) > version) {
      throw const FormatException(
        'That backup is from a newer version of Pip.',
      );
    }
    try {
      return AppData.fromParts(
        j['state'] as Map<String, dynamic>,
        [
          for (final e in j['log'] as List)
            LogEntry.fromJson(e as Map<String, dynamic>),
        ],
        [
          for (final e in j['drinks'] as List)
            DrinkEntry.fromJson(e as Map<String, dynamic>),
        ],
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('That backup is damaged.');
    }
  }

  AppData copy() => AppData.fromJson(
    jsonDecode(jsonEncode(toJson())) as Map<String, dynamic>,
  );
}
