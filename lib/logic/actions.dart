import 'dart:math';

import '../model/app_data.dart';
import 'activities.dart';
import 'days.dart';

const comboBonus = 5;
const comboWindow = Duration(minutes: 45);

DateTime? lastDone(AppData d, String id) {
  DateTime? best;
  for (final e in d.log) {
    if (e.activityId == id && (best == null || e.at.isAfter(best))) best = e.at;
  }
  return best;
}

/// The month as it would be in the southern hemisphere, so 1 is midsummer.
int _seasonMonth(AppData d, DateTime now) =>
    d.settings.southern ? now.month : (now.month + 5) % 12 + 1;

/// Usual days between doing it, or null if it's out of season.
double? gapFor(AppData d, Activity a, DateTime now) {
  final m = _seasonMonth(d, now);
  switch (a.id) {
    case 'g_water':
      if (m >= 5 && m <= 8) return null;
      return d.gaps[a.id] ?? (m == 12 || m <= 2 ? 2 : 4);
    case 'g_pick' when m >= 5 && m <= 10:
    case 'g_feed' when m >= 4 && m <= 8:
    case 'g_plant' when m >= 5 && m <= 7:
      return null;
    case 't_film':
      return videoPace(d, now);
    case 't_edit':
      // It's only suggested when there's footage waiting, so keep at it.
      return min(2, videoPace(d, now));
  }
  return d.gaps[a.id] ?? a.gap;
}

/// Days per video needed to be ready for 1 December.
double videoPace(AppData d, DateTime now) {
  final left = d.settings.videoTarget - videosFilmed(d, now);
  if (left <= 0) return 21;
  return (daysToTikTokmas(now) / left).clamp(1, 21).toDouble();
}

/// All 24 are already filmed, so the board starts there. Happens once.
void seedFilmedVideos(AppData d) {
  if (d.videosSeeded) return;
  d.videosSeeded = true;
  for (var n = 1; n <= d.settings.videoTarget; n++) {
    d.videos.add(
      Video(id: d.takeId(), title: 'Video $n', stage: VideoStage.filmed),
    );
  }
}

/// Last season's posted videos only count while it's still December.
int videosFilmed(AppData d, DateTime now) => d.videos
    .where(
      (v) =>
          v.stage == VideoStage.filmed ||
          v.stage == VideoStage.banked ||
          (v.stage == VideoStage.posted && now.month == 12),
    )
    .length;

int videosAt(AppData d, VideoStage s) =>
    d.videos.where((v) => v.stage == s).length;

Video? nextVideo(AppData d, String activityId) {
  final want = switch (activityId) {
    't_film' => VideoStage.idea,
    't_edit' => VideoStage.filmed,
    't_post' => VideoStage.banked,
    _ => null,
  };
  for (final v in d.videos) {
    if (v.stage == want) return v;
  }
  return null;
}

/// Full coins, unless it was done less than half its usual gap ago.
/// Filming, editing and posting always pay: each one is a real video.
int payFor(AppData d, String id, DateTime now) {
  final a = activity(id);
  if (const {'t_film', 't_edit', 't_post'}.contains(id)) return a.coins;
  final gap = gapFor(d, a, now) ?? a.gap;
  final last = lastDone(d, id);
  if (gap != null && last != null && daysBetween(last, now) < gap / 2) return 0;
  return a.coins;
}

/// Extra for hanging a load promptly.
int comboFor(AppData d, String id, DateTime now) {
  final l = switch (id) {
    'wash_hang' => d.washing,
    'sheets_hang' => d.sheets,
    _ => null,
  };
  final ready = l?.since;
  if (l?.step != LaundryStep.running || ready == null) return 0;
  return now.isBefore(ready.add(comboWindow)) ? comboBonus : 0;
}

void rollDay(AppData d, DateTime now) {
  final key = dayKey(now);
  if (d.dinner.day != key) d.dinner = Dinner(day: key);
}

/// Logs something as done and moves any chain along.
LogEntry complete(
  AppData d,
  String id,
  DateTime now, {
  int minutes = 0,
  bool byMe = true,
  int? videoId,
  String? label,
}) {
  rollDay(d, now);
  final a = activity(id);
  final coins = byMe ? payFor(d, id, now) + comboFor(d, id, now) : 0;
  _learn(d, a, now);

  var title = label ?? a.title;
  switch (id) {
    case 'wash':
      d.washing = _running(d, now);
    case 'sheets':
      d.sheets = _running(d, now);
    case 'wash_hang':
      d.washing = Laundry(step: LaundryStep.drying, since: now);
    case 'sheets_hang':
      d.sheets = Laundry(step: LaundryStep.drying, since: now);
    case 'wash_fold':
      d.washing = Laundry();
    case 'sheets_bed':
      d.sheets = Laundry();
    case 'protein':
      d.dinner.protein = true;
    case 'shop':
      if (d.dinner.plan == 'shop') d.dinner.protein = true;
      d.shopping.removeWhere((s) => s.got);
    case 'leftovers' || 'cook':
      d.dinner.eaten = true;
    case 'dishes':
      d.dinner.dishesDone = true;
    case 't_film' || 't_edit' || 't_post':
      for (final v in d.videos.where((v) => v.id == videoId)) {
        v.stage = switch (id) {
          't_film' => VideoStage.filmed,
          't_edit' => VideoStage.banked,
          _ => VideoStage.posted,
        };
        title =
            '${id == 't_film'
                ? 'Filmed'
                : id == 't_edit'
                ? 'Edited'
                : 'Posted'} "${v.title}"';
      }
  }
  d.snoozed.remove(id);

  final e = LogEntry(
    id: d.takeId(),
    activityId: id,
    label: title,
    at: now,
    minutes: minutes,
    coins: coins,
    byMe: byMe,
  );
  d.log.add(e);
  return e;
}

Laundry _running(AppData d, DateTime now) => Laundry(
  step: LaundryStep.running,
  since: now.add(Duration(minutes: d.settings.washMinutes)),
);

/// Drifts the usual gap towards what really happens.
void _learn(AppData d, Activity a, DateTime now) {
  final base = a.gap;
  // Watering follows the season and videos follow the countdown.
  if (base == null || a.group == 'TikTokmas' || a.id == 'g_water') return;
  final last = lastDone(d, a.id);
  if (last == null) return;
  final actual = daysBetween(last, now);
  final old = d.gaps[a.id] ?? base;
  // Doing it twice in a day says nothing about your rhythm.
  if (actual < old / 4) return;
  d.gaps[a.id] = max(base / 2, min(base * 2, old * 0.8 + actual * 0.2));
}

/// Records roughly when something last happened, for no coins.
void backdate(AppData d, String id, DateTime now, int daysAgo) {
  d.log.add(
    LogEntry(
      id: d.takeId(),
      activityId: id,
      label: activity(id).title,
      at: now.subtract(Duration(days: daysAgo)),
    ),
  );
}

LogEntry addIdeaEntry(AppData d, String title, DateTime now) {
  final t = title.trim();
  final id = d.takeId();
  final v = Video(id: id, title: t.isEmpty ? 'Mystery idea $id' : t);
  d.videos.add(v);
  return complete(d, 't_idea', now, label: 'Idea: ${v.title}');
}
