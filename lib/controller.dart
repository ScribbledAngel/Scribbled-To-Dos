import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'data/notifier.dart';
import 'data/store.dart';
import 'logic/actions.dart';
import 'logic/activities.dart';
import 'logic/days.dart';
import 'logic/drinks.dart' as drinks;
import 'logic/engine.dart';
import 'logic/voice.dart';
import 'model/app_data.dart';

enum Mood { happy, cheeky, shouting, sleepy }

class ChatLine {
  ChatLine(this.text, {required this.fromPip, this.isPrompt = false});
  final String text;
  final bool fromPip;
  final bool isPrompt;
}

/// Runs the conversation: what Pip says, and what your taps do.
class PipController extends ChangeNotifier {
  PipController({
    required this.data,
    required this.voice,
    this.store,
    this.notifier,
    DateTime Function()? clock,
    Random? random,
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? Random();

  AppData data;
  final PipVoice voice;
  final Store? store;
  final Notifier? notifier;
  final DateTime Function() _clock;
  final Random _random;

  final List<ChatLine> chat = [];
  Prompt? prompt;
  int? freeMinutes;
  bool saveFailed = false;

  DateTime? _freeUntil;
  DateTime _promptAt = DateTime(2000);
  final Map<String, DateTime> _skipped = {};
  bool _soften = false;

  AppData? _before;
  void Function()? _redoAsSomeoneElse;

  DateTime get now => _clock();
  bool get tired => isTired(data, now);
  Energy get energy => energyNow(data, now);
  bool get brainFull => isBrainFull(data, now);
  int get coins => drinks.coinBalance(data);
  bool get canUndo => _before != null;
  bool get canSayNotMe => _redoAsSomeoneElse != null;

  Mood get mood {
    if (tired || now.hour >= 22 || now.hour < 5) return Mood.sleepy;
    return switch (data.settings.cheek) {
      Cheek.polite => Mood.happy,
      Cheek.cheeky => Mood.cheeky,
      Cheek.gordon => Mood.shouting,
    };
  }

  // ---- Coming and going

  /// When the app opens or comes back to the front.
  void open() {
    final t = now;
    final seen = data.lastSeen;
    final away = seen != null && daysBetween(seen, t) >= 4;
    if (chat.isEmpty || seen == null || t.difference(seen).inHours >= 3) {
      _soften = away;
      chat.clear();
      _pip(
        _line(
          away
              ? 'welcome_back'
              : t.hour >= 4 && t.hour < 12
              ? 'hello_morning'
              : t.hour >= 17 || t.hour < 4
              ? 'hello_evening'
              : 'hello_day',
        ),
      );
      _next();
    } else {
      tick();
    }
    data.lastSeen = t;
    _commit();
  }

  /// Every so often while open, so the suggestion never goes stale.
  void tick() {
    final t = now;
    data.timers.removeWhere((x) => t.difference(x.endsAt).inMinutes >= 10);
    if (_freeUntil != null && t.isAfter(_freeUntil!)) {
      freeMinutes = null;
      _freeUntil = null;
    }
    // Leave a follow-up question alone until it's answered.
    final asking = const {'q_when', 'q_where', 'q_forgot'}.contains(prompt?.id);
    final laundryDue =
        _laundryDue(data.washing, 'wash_hang') ||
        _laundryDue(data.sheets, 'sheets_hang');
    if (!asking &&
        (_forgotten ||
            (data.active == null &&
                (t.difference(_promptAt).inMinutes >= 30 || laundryDue)))) {
      _next();
    }
    notifyListeners();
  }

  /// The machine finished after Pip last spoke.
  bool _laundryDue(Laundry l, String id) =>
      l.step == LaundryStep.running &&
      l.since!.isBefore(now) &&
      l.since!.isAfter(_promptAt) &&
      prompt?.id != id;

  bool get _forgotten {
    final a = data.active;
    if (a == null || (data.snoozed['q_forgot']?.isAfter(now) ?? false)) {
      return false;
    }
    return now.difference(a.startedAt).inMinutes >
        max(a.minutes * 3, a.minutes + 60);
  }

  // ---- What Pip says next

  void _next() {
    final t = now;
    _promptAt = t;
    rollDay(data, t);
    // An unanswered suggestion is replaced, not piled up.
    if (chat.isNotEmpty && chat.last.isPrompt) chat.removeLast();

    final a = data.active;
    if (a != null) {
      if (!_forgotten) {
        prompt = null;
        return;
      }
      final mins = t.difference(a.startedAt).inMinutes;
      _show(
        Prompt(
          id: 'q_forgot',
          reason: 'The timer is still running.',
          options: const [
            Option('finished', 'Finished it'),
            Option('still', 'Still at it'),
            Option('no', "Didn't happen"),
          ],
        ),
        _line('q_forgot', {'title': a.title, 'minutes': mins}),
      );
      return;
    }
    if (data.place == Place.work) {
      prompt = null;
      _pip(_line('work'), isPrompt: true);
      return;
    }
    _skipped.removeWhere((_, until) => t.isAfter(until));
    final p = pick(
      data,
      t,
      _random,
      skip: _skipped.keys.toSet(),
      freeMinutes: freeMinutes,
    );
    if (p == null) {
      prompt = null;
      _pip(
        freeMinutes == null
            ? _line('empty')
            : _line('empty_time', {'minutes': freeMinutes}),
        isPrompt: true,
      );
      return;
    }
    final lateKey = '${p.id}.late';
    _show(
      p,
      _line(p.late && voice.has(lateKey) ? lateKey : p.id, {
        'days': p.days,
        'video': p.video?.title,
      }),
    );
  }

  void _show(Prompt p, String line) {
    prompt = p;
    _promptAt = now;
    _pip(line, isPrompt: true);
  }

  String _line(String key, [Map<String, Object?> vars = const {}]) => voice.say(
    key,
    data.settings.cheek,
    vars: vars,
    soften: _soften || tired || brainFull,
  );

  void _pip(String text, {bool isPrompt = false}) =>
      _add(ChatLine(text, fromPip: true, isPrompt: isPrompt));

  void _you(String text) {
    // It's been answered, so it stays in the conversation.
    if (chat.isNotEmpty && chat.last.isPrompt) {
      final last = chat.removeLast();
      chat.add(ChatLine(last.text, fromPip: true));
    }
    _add(ChatLine(text, fromPip: false));
  }

  void _add(ChatLine l) {
    chat.add(l);
    if (chat.length > 40) chat.removeAt(0);
  }

  // ---- Your answers

  void answer(Option o) {
    final p = prompt;
    if (p == null) return;
    _clearUndo();
    _you(o.label);
    prompt = null;
    if (p.isQuestion) {
      _answerQuestion(p, o.id);
    } else {
      _answerSuggestion(p, o.id);
    }
    _commit();
  }

  void _answerSuggestion(Prompt p, String o) {
    final id = p.activityId!;
    switch (o) {
      case 'doing':
        data.active = ActiveTask(
          activityId: id,
          title: p.title,
          startedAt: now,
          minutes: p.minutes,
          videoId: p.video?.id,
        );
        data.snoozed.remove('q_forgot');
        _pip(_line('started'));
      case 'done':
        final a = activity(id);
        if (id == 'wash' || id == 'sheets') {
          _askFollowUp('q_where', id, 'Then I know the next step.', const [
            Option('running', 'In the machine'),
            Option('drying', 'Hung up'),
            Option('finished', 'All finished'),
          ]);
        } else if (a.gap != null &&
            a.kind == Kind.chore &&
            lastDone(data, id) == null) {
          _askFollowUp(
            'q_when',
            id,
            "It's my first time asking about this one.",
            const [
              Option('0', 'Today'),
              Option('3', 'A few days ago'),
              Option('8', 'A week or so'),
              Option('30', 'Ages ago'),
            ],
          );
        } else {
          _finish(id, videoId: p.video?.id);
        }
      case 'later':
        data.snoozed[id] = now.add(snoozeFor(id));
        _pip(_line('later'));
        _next();
      case 'else':
        _skipped[id] = now.add(const Duration(minutes: 30));
        _pip(_line('else'));
        _next();
    }
  }

  void _askFollowUp(
    String q,
    String about,
    String reason,
    List<Option> options,
  ) {
    _followUp = about;
    _show(Prompt(id: q, reason: reason, options: options), _line(q));
  }

  String? _followUp;

  void _answerQuestion(Prompt p, String o) {
    if (o == 'later') {
      data.snoozed[p.id] = now.add(snoozeFor(p.id));
      _pip(_line('later'));
      _next();
      return;
    }
    final dinner = data.dinner;
    switch ((p.id, o)) {
      case ('q_leftovers', 'yes'):
        dinner.leftovers = true;
      case ('q_leftovers', 'no'):
        dinner.leftovers = false;
      case ('q_leftovers', _):
        dinner.eaten = true;
        _pip(_line('noted'));
      case ('q_protein', 'yes'):
        dinner.protein = true;
        _pip(_line('noted'));
      case ('q_protein', 'getting'):
        // Straight to it, and don't ask again while it's being fetched.
        data.snoozed['q_protein'] = now.add(snoozeFor('q_protein'));
        _show(
          suggest(
            data,
            'protein',
            now,
            why: const ['So it has time to defrost.'],
          ),
          _line('protein'),
        );
        return;
      case ('q_protein', _):
        dinner.protein = false;
      case ('q_plan', _):
        dinner.plan = o;
      case ('q_when', '0'):
        _finish(_followUp!);
        return;
      case ('q_when', _):
        backdate(data, _followUp!, now, int.parse(o));
        _pip(_line('noted'));
      case ('q_where', _):
        final id = _followUp!;
        _finish(
          id,
          then: () {
            final l = Laundry(
              step: switch (o) {
                'running' => LaundryStep.running,
                'drying' => LaundryStep.drying,
                _ => LaundryStep.idle,
              },
              since: switch (o) {
                'running' => now.add(
                  Duration(minutes: data.settings.washMinutes),
                ),
                'drying' => now,
                _ => null,
              },
            );
            id == 'wash' ? data.washing = l : data.sheets = l;
          },
        );
        return;
      case ('q_forgot', 'finished'):
        finishActive(guess: true);
        return;
      case ('q_forgot', 'still'):
        data.snoozed['q_forgot'] = now.add(const Duration(hours: 1));
        _pip(_line('noted'));
      case ('q_forgot', _):
        stopActive();
        return;
    }
    _next();
  }

  /// Done with the thing you said you were doing.
  void finishActive({bool guess = false}) {
    final a = data.active;
    if (a == null) return;
    if (!guess) _you('Done!');
    final mins = guess
        ? a.minutes
        : max(1, now.difference(a.startedAt).inMinutes);
    _finish(a.activityId, minutes: mins, videoId: a.videoId);
    _commit();
  }

  void stopActive() {
    if (data.active == null) return;
    _clearUndo();
    // Otherwise it'd be the very next suggestion.
    data.snoozed[data.active!.activityId] = now.add(
      snoozeFor(data.active!.activityId),
    );
    data.active = null;
    _pip(_line('stopped'));
    _next();
    _commit();
  }

  /// Logs it, with undo. The undo snapshot is taken before anything changes.
  void _finish(
    String id, {
    int minutes = 0,
    int? videoId,
    bool byMe = true,
    void Function()? then,
  }) {
    _before = data.copy();
    data.active = null;
    final combo = byMe && comboFor(data, id, now) > 0;
    final e = complete(
      data,
      id,
      now,
      minutes: minutes,
      videoId: videoId,
      byMe: byMe,
    );
    then?.call();
    _redoAsSomeoneElse = byMe
        ? () => _finish(
            id,
            minutes: minutes,
            videoId: videoId,
            byMe: false,
            then: then,
          )
        : null;
    _pip(
      _line(
        !byMe
            ? 'not_me'
            : e.coins == 0
            ? 'done_nocoins'
            : combo
            ? 'done_combo'
            : 'done',
        {'coins': e.coins},
      ),
    );
    _next();
  }

  void undo() {
    if (!canUndo) return;
    _restore();
    _pip(_line('undone'));
    _next();
    _commit();
  }

  void notMe() {
    final redo = _redoAsSomeoneElse;
    if (redo == null) return;
    _restore();
    _you("Wasn't me");
    redo();
    _commit();
  }

  void _restore() {
    // Ids are never reused, or the saved row would be mistaken for the old one.
    final next = data.nextId;
    data = _before!;
    data.nextId = max(next, data.nextId);
    _clearUndo();
    prompt = null;
    if (chat.isNotEmpty && chat.last.isPrompt) chat.removeLast();
  }

  void _clearUndo() {
    _before = null;
    _redoAsSomeoneElse = null;
  }

  // ---- Telling Pip things

  void setPlace(Place p) {
    if (p == data.place) return;
    _clearUndo();
    data.place = p;
    if (p != Place.work) {
      _pip(_line(p == Place.home ? 'place_home' : 'place_out'));
    }
    _next();
    _commit();
  }

  /// Lasts until 4am, then it's a fresh day.
  void setEnergy(Energy e) {
    _clearUndo();
    final was = energy, full = brainFull;
    data
      ..energy = e
      ..brainFull = full
      ..feelingUntil = next4am(now);
    _you(switch (e) {
      Energy.low => "I'm knackered",
      Energy.high => "I'm full of beans",
      Energy.okay => was == Energy.low ? "I've perked up" : "I've calmed down",
    });
    _pip(
      _line(switch (e) {
        Energy.low => 'tired_on',
        Energy.high => 'energy_high',
        Energy.okay => was == Energy.low ? 'tired_off' : 'noted',
      }),
    );
    _next();
    _commit();
  }

  void toggleBrainFull() {
    _clearUndo();
    final was = brainFull, e = energy;
    data
      ..energy = e
      ..brainFull = !was
      ..feelingUntil = next4am(now);
    _you(was ? 'I can think again' : "My brain's full");
    _pip(_line(was ? 'noted' : 'brain_full'));
    _next();
    _commit();
  }

  void buy(Reward r) {
    final before = data.copy();
    if (drinks.buyReward(data, r, now) == null) return;
    _before = before;
    _redoAsSomeoneElse = null;
    _you(r.name);
    _pip(_line('bought', {'reward': r.name}));
    _next();
    _commit();
  }

  /// Null means there's no hurry.
  void setFreeTime(int? minutes) {
    _clearUndo();
    freeMinutes = minutes;
    _freeUntil = minutes == null ? null : now.add(Duration(minutes: minutes));
    _you(minutes == null ? 'No hurry' : "I've got $minutes minutes");
    if (minutes != null) _pip(_line('got_time', {'minutes': minutes}));
    _next();
    _commit();
  }

  void drink(DrinkKind kind) {
    _before = data.copy();
    _redoAsSomeoneElse = null;
    final had = drinks.leftThisWeek(data, kind, now);
    final e = drinks.haveDrink(data, kind, now);
    _you(
      kind == DrinkKind.coffee ? 'Having a coffee' : 'Having an energy drink',
    );
    _pip(
      _line(
        had == 0
            ? 'drink_over'
            : e.anyway
            ? 'drink_anyway'
            : now.hour >= data.settings.cutOffHour || now.hour < 4
            ? 'drink_late'
            : had == 1
            ? 'drink_last'
            : kind == DrinkKind.coffee
            ? 'drink_coffee'
            : 'drink_can',
      ),
    );
    _next();
    _commit();
  }

  /// Pip never tells the same story twice in a row.
  void tellHandStory() {
    final all = voice.handStories;
    if (all.isEmpty) return;
    final fresh = [
      for (var i = 0; i < all.length; i++)
        if (!data.handStories.contains(i)) i,
    ];
    var i = _random.nextInt(all.length);
    if (fresh.isNotEmpty) {
      i = fresh[_random.nextInt(fresh.length)];
    } else if (i == _lastStory) {
      i = (i + 1) % all.length;
    }
    _lastStory = i;
    data.handStories.add(i);
    _you('What happened to your hand?');
    _pip(all[i]);
    _next();
    _commit();
  }

  int? _lastStory;

  void addIdea(String title) {
    final suggested = prompt?.id == 't_idea';
    _before = data.copy();
    _redoAsSomeoneElse = null;
    addIdeaEntry(data, title, now);
    if (suggested) _you(data.videos.last.title);
    _pip(_line('idea_saved'));
    _next();
    _commit();
  }

  /// For edits made on the other screens.
  void change(void Function(AppData d) edit) {
    _clearUndo();
    edit(data);
    _next();
    _commit();
  }

  // ---- Pan timers

  void addTimer(int minutes) {
    data.timers.add(
      PanTimer(
        id: data.takeId(),
        label: '$minutes min',
        endsAt: now.add(Duration(minutes: minutes)),
      ),
    );
    _commit();
  }

  void removeTimer(PanTimer t) {
    data.timers.remove(t);
    _commit();
  }

  // ---- Saving

  Future<void> replaceAll(AppData d) async {
    // Saved first: if that fails, what's on screen stays as it was.
    await store?.save(d, replace: true);
    data = d;
    _clearUndo();
    chat.clear();
    _next();
    _commit();
  }

  void _commit() {
    unawaited(notifier?.sync(reminders()));
    final s = store?.save(data);
    if (s != null) {
      unawaited(
        s.then(
          (_) => _saveResult(false),
          onError: (Object e) {
            debugPrint('Save failed: $e');
            _saveResult(true);
          },
        ),
      );
    }
    notifyListeners();
  }

  void _saveResult(bool failed) {
    if (failed == saveFailed) return;
    saveFailed = failed;
    notifyListeners();
  }

  @visibleForTesting
  List<Reminder> reminders() => [
    if (data.washing.step == LaundryStep.running)
      Reminder(
        1,
        data.washing.since!,
        "Washing's finished",
        'Hang it within 45 minutes for bonus coins.',
      ),
    if (data.sheets.step == LaundryStep.running)
      Reminder(
        2,
        data.sheets.since!,
        'Sheets are finished',
        'Hang them within 45 minutes for bonus coins.',
      ),
    for (final t in data.timers)
      Reminder(
        1000 + t.id,
        t.endsAt,
        'Ding! ${t.label} is up',
        'Check your pan, chef.',
      ),
  ];
}
