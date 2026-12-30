import '../model/app_data.dart';
import 'days.dart';

const coffeePrice = 20, canPrice = 40;
const defaultCoffees = 5, defaultCans = 3;

int coinBalance(AppData d) =>
    d.log.fold<int>(0, (s, e) => s + e.coins) -
    d.drinks.fold<int>(0, (s, e) => s + e.cost) -
    d.purchases.fold<int>(0, (s, e) => s + e.cost);

/// Buys a reward, or returns null if there aren't enough coins.
Purchase? buyReward(AppData d, Reward r, DateTime now) {
  if (coinBalance(d) < r.price) return null;
  final p = Purchase(id: d.takeId(), name: r.name, at: now, cost: r.price);
  d.purchases.add(p);
  return p;
}

Pool poolFor(AppData d, DateTime now) {
  final week = weekStart(now);
  var best = Pool(from: week, coffees: defaultCoffees, cans: defaultCans);
  DateTime? bestFrom;
  for (final p in d.pools) {
    if (!p.from.isAfter(week) &&
        (bestFrom == null || !p.from.isBefore(bestFrom))) {
      best = p;
      bestFrom = p.from;
    }
  }
  return best;
}

/// What the pool will be from next Monday.
Pool nextPool(AppData d, DateTime now) => poolFor(d, nextWeek(now));

/// Changes only ever start next Monday. No topping up on a bad Thursday.
void setNextPool(
  AppData d,
  DateTime now, {
  required int coffees,
  required int cans,
}) {
  final from = nextWeek(now);
  d.pools.removeWhere((p) => !p.from.isBefore(from));
  d.pools.add(Pool(from: from, coffees: coffees, cans: cans));
}

int hadThisWeek(AppData d, DrinkKind kind, DateTime now) {
  final from = weekStart(now), to = nextWeek(now);
  return d.drinks
      .where((e) => e.kind == kind && !e.at.isBefore(from) && e.at.isBefore(to))
      .length;
}

int leftThisWeek(AppData d, DrinkKind kind, DateTime now) {
  final left = poolFor(d, now).of(kind) - hadThisWeek(d, kind, now);
  return left < 0 ? 0 : left;
}

int priceOf(AppData d, DrinkKind kind, DateTime now) {
  if (kind == DrinkKind.can) return canPrice;
  final firstThisWeek = hadThisWeek(d, DrinkKind.coffee, now) == 0;
  return d.settings.firstCoffeeFree && firstThisWeek ? 0 : coffeePrice;
}

bool canBuy(AppData d, DrinkKind kind, DateTime now) =>
    leftThisWeek(d, kind, now) > 0 && coinBalance(d) >= priceOf(d, kind, now);

/// Logs a drink. If it can't be bought it still counts, at no cost: the point
/// is an honest number, not a debt.
DrinkEntry haveDrink(AppData d, DrinkKind kind, DateTime now) {
  final ok = canBuy(d, kind, now);
  final e = DrinkEntry(
    id: d.takeId(),
    kind: kind,
    at: now,
    cost: ok ? priceOf(d, kind, now) : 0,
    anyway: !ok,
  );
  d.drinks.add(e);
  return e;
}
