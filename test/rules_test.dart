import 'package:flutter_test/flutter_test.dart';
import 'package:scribbled_todos/logic/actions.dart';
import 'package:scribbled_todos/logic/activities.dart';
import 'package:scribbled_todos/logic/days.dart';
import 'package:scribbled_todos/logic/drinks.dart';
import 'package:scribbled_todos/logic/engine.dart';
import 'package:scribbled_todos/model/app_data.dart';

import 'helpers.dart';

void main() {
  // A Tuesday.
  DateTime at(int h, [int m = 0]) => DateTime(2027, 1, 5, h, m);
  List<String> ids(AppData d, DateTime t, {int? free}) => [
    for (final c in candidates(d, t, freeMinutes: free)) c.prompt.id,
  ];

  group('deciding', () {
    test('work is silent', () {
      expect(candidates(AppData()..place = Place.work, at(12)), isEmpty);
    });

    test('nothing noisy at night, and house jobs only at home', () {
      expect(ids(AppData(), at(21)), isNot(contains('vacuum')));
      expect(ids(AppData(), at(12)), contains('vacuum'));
      expect(
        ids(AppData()..place = Place.out, at(12)),
        isNot(contains('vacuum')),
      );
    });

    test('something just done stays quiet, then climbs, then levels off', () {
      double? score(int daysAgo) {
        final d = AppData();
        done(d, 'vacuum', at(12).subtract(Duration(days: daysAgo)));
        for (final c in candidates(d, at(12))) {
          if (c.prompt.id == 'vacuum') return c.score;
        }
        return null;
      }

      expect(score(1), isNull);
      expect(score(7)!, closeTo(1, 0.01));
      expect(score(14)!, greaterThan(score(7)!));
      expect(score(300)!, lessThan(2));
    });

    test('only offers what fits the time you have', () {
      for (final c in candidates(AppData(), at(12), freeMinutes: 10)) {
        expect(c.prompt.minutes, lessThanOrEqualTo(10));
      }
    });

    test('when tired, a rest beats housework', () {
      final d = AppData()
        ..energy = Energy.low
        ..feelingUntil = next4am(at(19));
      d.dinner = Dinner(day: dayKey(at(19)), eaten: true, dishesDone: true);
      expect(ids(d, at(19)).first, 'rest');
    });

    test('three chores in a row brings up something nicer', () {
      final d = AppData();
      for (final a in activities.where((a) => a.gap != null)) {
        done(d, a.id, at(10).subtract(Duration(days: a.gap!.ceil())));
      }
      for (final id in ['bins', 'benches', 'toilet']) {
        done(d, id, at(10));
      }
      final kind = activity(ids(d, at(11)).first).kind;
      expect(kind, anyOf(Kind.fun, Kind.project));
    });

    test('wet washing beats starting something else', () {
      final d = AppData()
        ..washing = Laundry(step: LaundryStep.running, since: at(11));
      expect(ids(d, at(10, 30)), isNot(contains('wash_hang')));
      expect(ids(d, at(11, 5)).first, 'wash_hang');
      expect(ids(d, at(11, 5)), isNot(contains('sheets')));
    });

    test('the bed gets made before midnight', () {
      final d = AppData()
        ..sheets = Laundry(step: LaundryStep.drying, since: at(11));
      expect(ids(d, at(12)), isNot(contains('sheets_bed')));
      expect(ids(d, at(20)).first, 'sheets_bed');
    });

    test('the garden follows the season', () {
      final jan = DateTime(2027, 1, 5, 8), jul = DateTime(2027, 7, 6, 8);
      expect(ids(AppData(), jan), contains('g_water'));
      expect(ids(AppData(), jul), isNot(contains('g_water')));
      final north = AppData()..settings.southern = false;
      expect(ids(north, jan), isNot(contains('g_water')));
      expect(ids(north, jul), contains('g_water'));
    });

    test('every suggestion explains itself', () {
      for (var h = 0; h < 24; h++) {
        for (final c in candidates(AppData(), at(h))) {
          expect(c.prompt.reason, isNotEmpty);
        }
      }
    });
  });

  group('feelings', () {
    AppData feeling(Energy e, {bool full = false}) => AppData()
      ..energy = e
      ..brainFull = full
      ..feelingUntil = next4am(at(12));
    double score(AppData d, String id, {int? free}) => candidates(
      d,
      at(12),
      freeMinutes: free,
    ).firstWhere((c) => c.prompt.id == id).score;

    test('energy moves the big jobs up and down', () {
      final okay = score(AppData(), 'workout');
      expect(score(feeling(Energy.high), 'workout'), greaterThan(okay));
      expect(score(feeling(Energy.low), 'workout'), lessThan(okay));
      expect(
        score(feeling(Energy.low), 'yoga'),
        greaterThan(score(AppData(), 'yoga')),
      );
    });

    test('a full brain puts off anything fiddly', () {
      final d = feeling(Energy.okay, full: true);
      expect(score(d, 'shelf'), lessThan(score(AppData(), 'shelf') - 1));
      expect(score(d, 'yoga'), score(AppData(), 'yoga'));
    });

    test('it wears off overnight', () {
      final d = feeling(Energy.low, full: true);
      final tomorrow = at(12).add(const Duration(days: 1));
      expect(energyNow(d, tomorrow), Energy.okay);
      expect(isBrainFull(d, tomorrow), isFalse);
    });
  });

  group('parts of life', () {
    test('switching one off silences all of it', () {
      for (final area in Area.values) {
        final d = AppData()..areasOff = {area};
        for (var h = 0; h < 24; h++) {
          for (final c in candidates(d, at(h))) {
            final id = c.prompt.activityId;
            expect(id == null ? Area.home : activity(id).area, isNot(area));
          }
        }
      }
    });

    test('Mochi gets one session, then a nap', () {
      final d = AppData();
      complete(d, 'm_treats', at(11));
      double best(DateTime t) => candidates(
        d,
        t,
      ).where((c) => activity(c.prompt.id).area == Area.mochi).first.score;
      expect(best(at(12)), lessThan(0.5));
      expect(best(at(13, 59)), lessThan(0.5));
      d.dinner = Dinner(day: dayKey(at(12)), eaten: true, dishesDone: true);
      expect(best(at(15)), greaterThan(0.9));
    });

    test('a missed session is never called late', () {
      final d = AppData();
      done(d, 'm_recall', at(9).subtract(const Duration(days: 40)));
      final p = suggest(d, 'm_recall', at(9));
      expect(p.reason.toLowerCase(), isNot(contains('usual')));
      expect(p.reason, contains('40 days ago'));
    });
  });

  test('rewards cost coins and can never put you in debt', () {
    final d = AppData();
    final film = Reward(name: 'Movie night', price: 80);
    done(d, 'cook', at(1), coins: 100);
    expect(buyReward(d, film, at(9)), isNotNull);
    expect(coinBalance(d), 20);
    expect(buyReward(d, film, at(9)), isNull);
    expect(coinBalance(d), 20);
    expect(leftThisWeek(d, DrinkKind.coffee, at(9)), 5);
  });

  group('learning', () {
    test('usual gaps drift to your rhythm but stay sensible', () {
      final d = AppData();
      var t = at(12);
      for (var i = 0; i < 40; i++) {
        complete(d, 'vacuum', t);
        t = t.add(const Duration(days: 60));
      }
      expect(gapFor(d, activity('vacuum'), t), closeTo(14, 0.1));
    });

    test('doing it twice in a day teaches nothing', () {
      final d = AppData();
      complete(d, 'vacuum', at(9));
      complete(d, 'vacuum', at(15));
      expect(d.gaps, isEmpty);
    });
  });

  group('coins', () {
    test('no farming: too soon pays nothing', () {
      final d = AppData();
      expect(complete(d, 'vacuum', at(9)).coins, 10);
      expect(complete(d, 'vacuum', at(10)).coins, 0);
      expect(
        complete(d, 'vacuum', at(9).add(const Duration(days: 6))).coins,
        10,
      );
    });

    test("someone else's work resets the clock but doesn't pay", () {
      final d = AppData();
      expect(complete(d, 'vacuum', at(9), byMe: false).coins, 0);
      expect(ids(d, at(10)), isNot(contains('vacuum')));
    });

    test('hanging promptly pays a bonus', () {
      final d = AppData()
        ..washing = Laundry(step: LaundryStep.running, since: at(11));
      expect(complete(d.copy(), 'wash_hang', at(11, 30)).coins, 15);
      expect(complete(d.copy(), 'wash_hang', at(13)).coins, 10);
    });
  });

  group('drinks', () {
    AppData rich() {
      final d = AppData();
      done(d, 'cook', at(1), coins: 1000);
      return d;
    }

    test('first coffee of the week is free but uses the pool', () {
      final d = AppData();
      final e = haveDrink(d, DrinkKind.coffee, at(8));
      expect((e.cost, e.anyway), (0, false));
      expect(leftThisWeek(d, DrinkKind.coffee, at(9)), 4);
      expect(priceOf(d, DrinkKind.coffee, at(9)), 20);
      final tomorrow = at(9).add(const Duration(days: 1));
      expect(priceOf(d, DrinkKind.coffee, tomorrow), 20);
      expect(priceOf(d, DrinkKind.coffee, DateTime(2027, 1, 11, 8)), 0);
    });

    test('no amount of coins buys a fourth can', () {
      final d = rich();
      for (var i = 0; i < 3; i++) {
        expect(haveDrink(d, DrinkKind.can, at(9)).anyway, isFalse);
      }
      final before = coinBalance(d);
      expect(canBuy(d, DrinkKind.can, at(9)), isFalse);
      expect(haveDrink(d, DrinkKind.can, at(9)).anyway, isTrue);
      expect(coinBalance(d), before);
      expect(leftThisWeek(d, DrinkKind.can, at(9)), 0);
    });

    test('no coins means no debt, but it still counts', () {
      final d = AppData();
      expect(haveDrink(d, DrinkKind.can, at(9)).anyway, isTrue);
      expect(coinBalance(d), 0);
      expect(leftThisWeek(d, DrinkKind.can, at(9)), 2);
    });

    test('refills on Monday and coins carry over', () {
      final d = rich();
      haveDrink(d, DrinkKind.can, at(9));
      final sunday = DateTime(2027, 1, 10, 23, 59),
          monday = DateTime(2027, 1, 11);
      expect(leftThisWeek(d, DrinkKind.can, sunday), 2);
      expect(leftThisWeek(d, DrinkKind.can, monday), 3);
      expect(coinBalance(d), 960);
    });

    test('pool changes wait for Monday, then stick', () {
      final d = AppData();
      setNextPool(d, at(9), coffees: 7, cans: 1);
      setNextPool(d, at(9), coffees: 8, cans: 1);
      expect(poolFor(d, at(9)).coffees, 5);
      expect(poolFor(d, DateTime(2027, 1, 11)).coffees, 8);
      expect(poolFor(d, DateTime(2027, 6, 1)).coffees, 8);
      expect(d.pools, hasLength(1));
    });

    test('weeks start on Monday across daylight saving', () {
      for (var i = 0; i < 400; i++) {
        final t = DateTime(2027, 1, 1 + i, 13);
        final w = weekStart(t);
        expect((w.weekday, w.hour), (DateTime.monday, 0));
        expect((nextWeek(t).weekday, nextWeek(t).hour), (DateTime.monday, 0));
      }
    });
  });

  group('TikTokmas', () {
    test('counts down to 1 December', () {
      expect(daysToTikTokmas(DateTime(2026, 12, 31)), 0);
      expect(daysToTikTokmas(DateTime(2027, 1, 1)), 334);
      expect(daysToTikTokmas(DateTime(2027, 11, 30)), 1);
    });

    test('a video moves along, and the pace picks up near December', () {
      final d = AppData();
      addIdeaEntry(d, 'Beans', at(9));
      final v = d.videos.single;
      complete(d, 't_film', at(10), videoId: v.id);
      expect(v.stage, VideoStage.filmed);
      complete(d, 't_edit', at(11), videoId: v.id);
      expect(v.stage, VideoStage.banked);
      expect(ids(d, at(12)), isNot(contains('t_post')));
      expect(ids(d, DateTime(2027, 12, 2, 12)), contains('t_post'));
      expect(videoPace(d, at(9)), greaterThan(10));
      expect(videoPace(d, DateTime(2027, 11, 20)), 1);
    });

    test('24 filmed videos means editing, not ideas or filming', () {
      final d = AppData();
      seedFilmedVideos(d);
      seedFilmedVideos(d);
      expect(videosAt(d, VideoStage.filmed), 24);
      final evening = ids(d, at(19));
      expect(evening, contains('t_edit'));
      expect(evening, isNot(contains('t_idea')));
      d.videos.add(Video(id: 999, title: 'Extra'));
      expect(ids(d, at(12)), isNot(contains('t_film')));
      final v = nextVideo(d, 't_edit')!;
      complete(d, 't_edit', at(19), videoId: v.id);
      expect(nextVideo(d, 't_edit')!.id, isNot(v.id));
      expect(gapFor(d, activity('t_edit'), at(20)), lessThanOrEqualTo(2));
    });

    test("last year's posted videos don't count in January", () {
      final d = AppData()
        ..videos = [
          for (var i = 0; i < 24; i++)
            Video(id: i, title: '$i', stage: VideoStage.posted),
        ];
      expect(videosFilmed(d, DateTime(2027, 12, 20)), 24);
      expect(videosFilmed(d, DateTime(2028, 1, 2)), 0);
    });
  });

  test('a normal week earns most of the drinks', () {
    // The week described in PLAN.md section 4.
    const week = {
      'cook': 3,
      'bins': 2,
      'benches': 3,
      'g_water': 3,
      'tidy': 2,
      'vacuum': 1,
      'dishes': 3,
      'wash_hang': 2,
      'bathroom': 1,
      't_film': 1,
    };
    final earned = week.entries.fold(
      0,
      (s, e) => s + activity(e.key).coins * e.value,
    );
    expect(earned, inInclusiveRange(200, 260));
    expect(defaultCoffees * coffeePrice + defaultCans * canPrice, 220);
  });
}
