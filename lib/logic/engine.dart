import 'dart:math';

import '../model/app_data.dart';
import 'actions.dart';
import 'activities.dart';
import 'days.dart';

class Option {
  const Option(this.id, this.label);
  final String id;
  final String label;
}

/// What Pip wants to say next: a quick question or a suggestion.
class Prompt {
  Prompt({
    required this.id,
    required this.options,
    required this.reason,
    this.activityId,
    this.title = '',
    this.minutes = 0,
    this.coins = 0,
    this.days,
    this.late = false,
    this.video,
  });

  /// The activity id, or a question id starting with `q_`.
  final String id;
  final String? activityId;
  final String title;
  final int minutes;
  final int coins;
  final String reason;
  final List<Option> options;

  /// Whole days since it was last done, if known.
  final int? days;

  /// Well past its usual gap. Only ever used to pick a cheekier line.
  final bool late;
  final Video? video;

  bool get isQuestion => activityId == null;
}

const suggestionOptions = [
  Option('doing', 'Doing it'),
  Option('done', 'Already done'),
  Option('later', 'Not now'),
  Option('else', 'Something else'),
];

const _later = Option('later', 'Ask me later');

class Scored {
  Scored(this.prompt, this.score);
  final Prompt prompt;
  final double score;
}

bool _feeling(AppData d, DateTime now) => d.feelingUntil?.isAfter(now) ?? false;

Energy energyNow(AppData d, DateTime now) =>
    _feeling(d, now) ? d.energy : Energy.okay;

bool isTired(AppData d, DateTime now) => energyNow(d, now) == Energy.low;

bool isBrainFull(AppData d, DateTime now) => _feeling(d, now) && d.brainFull;

/// How well something suits the way you feel. What you say about your energy
/// is the only thing that counts here; Pip never guesses it.
double feelingScore(AppData d, Activity a, DateTime now, int? freeMinutes) {
  if (a.id == 'rest') return 0; // Has its own rules.
  var s = 0.0;
  switch (energyNow(d, now)) {
    case Energy.low:
      s += const [0.2, -0.5, -1.2][a.work];
      // Low energy but not busy: something cosy.
      if (a.work == 0 && a.minutes >= 15 && !a.thinky) s += 0.2;
    case Energy.high:
      s += freeMinutes != null && freeMinutes <= 20
          ? (a.work == 0 ? 0.2 : 0)
          : const [0.0, 0.2, 0.5][a.work];
    case Energy.okay:
      break;
  }
  if (a.thinky && isBrainFull(d, now)) s -= 1.2;
  return s;
}

/// Builds the suggestion for one activity, with its reason.
Prompt suggest(
  AppData d,
  String id,
  DateTime now, {
  List<String> why = const [],
}) {
  final a = activity(id);
  final last = lastDone(d, id);
  final gap = gapFor(d, a, now);
  final days = last == null ? null : daysBetween(last, now);
  final video = nextVideo(d, id);
  final combo = comboFor(d, id, now);

  final reasons = [...why];
  if (id == 't_film' || id == 't_edit') {
    final to = daysToTikTokmas(now);
    reasons.add(
      to == 0
          ? "It's TikTokmas right now."
          : '$to days to TikTokmas, with ${videosAt(d, VideoStage.banked)} of '
                '${d.settings.videoTarget} videos ready.',
    );
  } else if (gap != null && a.area == Area.mochi) {
    // Never a missed session, just a nice idea.
    reasons.add(
      days == null
          ? "I haven't seen you two do this one yet."
          : 'You last did this one ${_ago(days)}.',
    );
  } else if (gap != null && a.kind != Kind.fun) {
    reasons.add(
      days == null
          ? "I don't know when this last happened."
          : 'Last done ${_ago(days)}. Your usual is about every ${_gap(gap)}.',
    );
  }
  if (combo > 0) reasons.add('+$combo coins if you catch it now.');
  if (id != 'rest' && a.work == 0 && isTired(d, now)) {
    reasons.add("You're tired, and this one's gentle.");
  } else if (a.work == 2 && energyNow(d, now) == Energy.high) {
    reasons.add("You've got the energy for a big one.");
  }

  return Prompt(
    id: id,
    activityId: id,
    title: video == null ? a.title : _videoTitle(id, video),
    minutes: a.minutes,
    coins: payFor(d, id, now) + combo,
    reason: reasons.isEmpty
        ? 'It just seemed like a good moment.'
        : reasons.join(' '),
    options: suggestionOptions,
    days: days?.floor(),
    late: days != null && days >= 2 && gap != null && days / gap >= 1.4,
    video: video,
  );
}

String _videoTitle(String id, Video v) => switch (id) {
  't_film' => 'Film "${v.title}"',
  't_edit' => 'Edit "${v.title}"',
  _ => 'Post "${v.title}"',
};

String _ago(double days) {
  if (days < 1) return 'less than a day ago';
  final n = days.floor();
  return n == 1 ? 'a day ago' : '$n days ago';
}

String _gap(double g) {
  final n = g.round();
  return n <= 1 ? 'day' : '$n days';
}

Prompt _question(String id, String reason, List<Option> options) =>
    Prompt(id: id, reason: reason, options: options);

/// Everything that makes sense right now, best first (before any randomness).
List<Scored> candidates(
  AppData d,
  DateTime now, {
  Set<String> skip = const {},
  int? freeMinutes,
}) {
  if (d.place == Place.work) return [];
  final out = <Scored>[];
  final home = d.place == Place.home;
  // 1am is still last night.
  final h = (now.hour + now.minute / 60) + (now.hour < 4 ? 24 : 0);
  final tired = isTired(d, now);

  bool blocked(String id) =>
      skip.contains(id) || (d.snoozed[id]?.isAfter(now) ?? false);

  void ask(String id, double score, String reason, List<Option> options) {
    if (d.areasOff.contains(Area.home)) return; // They're all about dinner.
    if (!blocked(id)) out.add(Scored(_question(id, reason, options), score));
  }

  void add(String id, double score, [List<String> why = const []]) {
    final a = activity(id);
    if (blocked(id) || d.switchedOff.contains(id)) return;
    if (d.areasOff.contains(a.area)) return;
    if (!a.places.contains(d.place) || !a.fits(now)) return;
    if (freeMinutes != null && a.minutes > freeMinutes) return;
    // Dinner and wet washing can't wait for a better mood.
    if (a.gap != null) score += feelingScore(d, a, now, freeMinutes);
    out.add(Scored(suggest(d, id, now, why: why), score));
  }

  _dinner(d, now, h, home, ask, add);
  _laundry(d, now, h, add);

  if (!home && d.shopping.any((s) => !s.got) && d.dinner.plan != 'shop') {
    add('shop', 1.4, ["You're out, and there's a list."]);
  }

  // Three chores in a row earns something nicer.
  final today = d.log
      .where((e) => e.byMe && dayKey(e.at) == dayKey(now))
      .toList();
  final recent = today.length < 3
      ? const <LogEntry>[]
      : today.sublist(today.length - 3);
  bool isJob(LogEntry e) =>
      const {Kind.chore, Kind.chain}.contains(activity(e.activityId).kind);
  final needsFun = recent.length == 3 && recent.every(isJob);
  // The same part of life twice running is enough for now.
  final lastArea =
      today.length >= 2 &&
          activity(today.last.activityId).area ==
              activity(today[today.length - 2].activityId).area
      ? activity(today.last.activityId).area
      : null;
  final mochiJustNow = today.any(
    (e) =>
        activity(e.activityId).area == Area.mochi &&
        now.difference(e.at).inHours < 3,
  );

  for (final a in activities) {
    if (a.gap == null) continue;
    final gap = gapFor(d, a, now);
    if (gap == null || !_ready(d, a.id, now)) continue;
    final last = lastDone(d, a.id);
    final r = last == null ? 1.0 : daysBetween(last, now) / gap;
    if (r < 0.6) continue;

    // Climbs with time, then levels off just under 2, so nothing nags forever.
    var score = 2 * r * r / (1 + r * r);
    final why = <String>[];
    if (a.id == 'rest') {
      score = min(score, 1) - 0.3;
      if (tired) {
        score += 1.5;
        why.add('You said you were knackered.');
      } else if (energyNow(d, now) == Energy.high) {
        score -= 0.6;
      }
      if (isBrainFull(d, now)) {
        score += 0.6;
        why.add("You said your brain's full.");
      }
      if (h >= 21) {
        score += 0.8;
        why.add("It's late.");
      }
    } else if (a.kind == Kind.chore && h >= 20) {
      score -= 0.4;
    }
    if (a.area == lastArea && a.id != 'rest') score -= 0.3;
    // One little session at a time. She needs a nap as well.
    if (a.area == Area.mochi && mochiJustNow) score -= 0.8;
    if (needsFun) {
      if (a.kind == Kind.fun || a.kind == Kind.project) {
        score += 0.6;
        why.add("You've just done three chores in a row.");
      } else {
        score -= 0.2;
      }
    }
    add(a.id, score, why);
  }

  out.sort((x, y) => y.score.compareTo(x.score));
  return out;
}

/// Extra conditions beyond time and place.
bool _ready(AppData d, String id, DateTime now) {
  final machineBusy =
      d.washing.step == LaundryStep.running ||
      d.sheets.step == LaundryStep.running;
  return switch (id) {
    'wash' => d.washing.step == LaundryStep.idle && !machineBusy,
    'sheets' => d.sheets.step == LaundryStep.idle && !machineBusy,
    // No more ideas or filming once there's enough footage.
    't_idea' =>
      videosAt(d, VideoStage.idea) < 5 &&
          videosFilmed(d, now) + videosAt(d, VideoStage.idea) <
              d.settings.videoTarget,
    't_film' =>
      nextVideo(d, id) != null && videosFilmed(d, now) < d.settings.videoTarget,
    't_edit' => nextVideo(d, id) != null,
    't_post' => now.month == 12 && nextVideo(d, id) != null,
    _ => true,
  };
}

typedef _Ask = void Function(String, double, String, List<Option>);
typedef _Add = void Function(String, double, [List<String>]);

void _dinner(AppData d, DateTime now, double h, bool home, _Ask ask, _Add add) {
  final x = d.dinner.day == dayKey(now) ? d.dinner : Dinner(day: dayKey(now));
  if (x.eaten) {
    if (!x.dishesDone) {
      add('dishes', h >= 20 ? 2.1 : 1.8, ["Dinner's done, the pans aren't."]);
    }
    return;
  }
  if (h < 14 || h >= 21.5) return;
  final evening = h >= 16.5;
  final base = evening ? 2.6 : 2.2;

  if (x.leftovers == true) {
    if (h >= 17) add('leftovers', 2.6, ['You said there were leftovers.']);
    return;
  }
  if (x.protein == true || x.plan == 'pantry') {
    if (h >= 17) {
      add('cook', 2.7, [
        x.plan == 'pantry'
            ? 'Freezer and pantry, as planned.'
            : "The protein's sorted.",
      ]);
    }
    return;
  }
  if (x.plan == 'shop') {
    add('shop', base, ['You picked the shop for dinner.']);
    return;
  }
  if (x.protein == false) {
    ask('q_plan', base, "There's nothing out for dinner.", const [
      Option('shop', 'Shop'),
      Option('pantry', 'Freezer and pantry'),
      _later,
    ]);
    return;
  }
  if (evening && x.leftovers == null) {
    ask('q_leftovers', base, "It's getting on for dinner time.", const [
      Option('yes', 'Yes'),
      Option('no', 'No'),
      Option('sorted', "Dinner's sorted"),
      _later,
    ]);
    return;
  }
  ask(
    'q_protein',
    base,
    evening
        ? 'Dinner needs a plan.'
        : 'It needs time to defrost before dinner.',
    [
      const Option('yes', 'Yes'),
      if (home) const Option('getting', "No, but I've got some"),
      Option('no', home ? "No, there's none" : 'No'),
      _later,
    ],
  );
}

void _laundry(AppData d, DateTime now, double h, _Add add) {
  final w = d.washing, s = d.sheets;
  bool due(Laundry l, LaundryStep step, Duration after) =>
      l.step == step && l.since != null && !now.isBefore(l.since!.add(after));

  if (due(w, LaundryStep.running, Duration.zero)) {
    add('wash_hang', 2.45, ["The machine's finished."]);
  }
  if (due(s, LaundryStep.running, Duration.zero)) {
    add('sheets_hang', 2.5, ["The machine's finished."]);
  }
  if (due(w, LaundryStep.drying, const Duration(hours: 4))) {
    add('wash_fold', 1.2 + min(1, daysBetween(w.since!, now)), [
      "It's been up long enough to be dry.",
    ]);
  }
  if (due(s, LaundryStep.drying, const Duration(hours: 3))) {
    add('sheets_bed', h >= 18 ? 2.9 : 1.6, [
      h >= 18 ? "You'll want a bed tonight." : 'The sheets should be dry.',
    ]);
  }
}

/// Pip's pick. Close calls get a little luck, so it isn't predictable.
Prompt? pick(
  AppData d,
  DateTime now,
  Random random, {
  Set<String> skip = const {},
  int? freeMinutes,
}) {
  Scored? best;
  var bestScore = double.negativeInfinity;
  for (final c in candidates(d, now, skip: skip, freeMinutes: freeMinutes)) {
    final s = c.score + random.nextDouble() * 0.15;
    if (s > bestScore) {
      best = c;
      bestScore = s;
    }
  }
  return best?.prompt;
}

/// How long Not now keeps something quiet.
Duration snoozeFor(String id) {
  if (id.startsWith('q_') ||
      const {'protein', 'shop', 'leftovers', 'cook', 'dishes'}.contains(id)) {
    return const Duration(minutes: 45);
  }
  return activity(id).gap == null
      ? const Duration(hours: 1)
      : const Duration(hours: 4);
}
