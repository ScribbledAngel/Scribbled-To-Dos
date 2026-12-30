import 'package:flutter/material.dart';

import '../controller.dart';
import '../logic/drinks.dart';
import '../logic/engine.dart';
import '../model/app_data.dart';
import 'pip.dart';
import 'shop.dart';
import 'theme.dart';

class NowScreen extends StatelessWidget {
  const NowScreen(this.c, {super.key, required this.openShopping});

  final PipController c;
  final VoidCallback openShopping;

  Future<void> _answer(BuildContext context, Option o) async {
    // An idea is finished by typing it, so skip the timer.
    if (c.prompt?.id == 't_idea' && (o.id == 'doing' || o.id == 'done')) {
      final t = await askText(
        context,
        'What\'s the idea?',
        hint: 'Christmas beans',
      );
      if (t != null) c.addIdea(t);
      return;
    }
    c.answer(o);
  }

  @override
  Widget build(BuildContext context) {
    final last = c.chat.isNotEmpty && c.chat.last.isPrompt ? c.chat.last : null;
    final history = last == null
        ? c.chat
        : c.chat.sublist(0, c.chat.length - 1);
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: _TopBar(c),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: _PlacePicker(c),
          ),
          _Tickets(c),
          if (c.saveFailed)
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: PaperCard(
                color: gold,
                child: Text(
                  "I couldn't save that. Check there's space on your phone.",
                ),
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                reverse: true,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight - 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final l in history) _Bubble(l),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          PipView(
                            mood: c.mood,
                            size: 128,
                            onTap: c.tellHandStory,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: c.data.active != null && c.prompt == null
                                ? _ActiveCard(c)
                                : _PromptCard(c, last?.text ?? '…'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _answers(context),
                      if (c.canUndo) _UndoRow(c),
                      const SizedBox(height: 4),
                      _MoodRow(c),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _answers(BuildContext context) {
    final a = c.data.active;
    final p = c.prompt;
    final buttons = <Widget>[
      if (p != null)
        for (final (i, o) in p.options.indexed)
          ChunkyButton(
            o.label,
            color: i == 0 ? (p.isQuestion ? teal : orange) : paper,
            onTap: () => _answer(context, o),
          )
      else if (a != null) ...[
        ChunkyButton(
          'Done!',
          color: teal,
          icon: Icons.check,
          onTap: c.finishActive,
        ),
        ChunkyButton('Stop, no drama', onTap: c.stopActive),
        if (a.activityId == 'shop')
          ChunkyButton('Shopping list', icon: Icons.list, onTap: openShopping),
        if (a.activityId == 'cook' || a.activityId == 'leftovers')
          for (final m in const [5, 10, 20])
            ChunkyButton(
              '$m min',
              color: gold,
              icon: Icons.timer_outlined,
              onTap: () => c.addTimer(m),
            ),
      ],
    ];
    return Column(
      children: [
        for (var i = 0; i < buttons.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(child: buttons[i]),
                if (i + 1 < buttons.length) ...[
                  const SizedBox(width: 10),
                  Expanded(child: buttons[i + 1]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar(this.c);
  final PipController c;

  @override
  Widget build(BuildContext context) {
    final pool = poolFor(c.data, c.now);
    Widget chip(
      IconData icon,
      String text,
      String label,
      Color color,
      VoidCallback? onTap,
    ) => Expanded(
      child: Semantics(
        label: label,
        button: onTap != null,
        excludeSemantics: true,
        onTap: onTap,
        child: GestureDetector(
          onTap: onTap,
          child: PaperCard(
            color: color,
            padding: 9,
            child: SizedBox(
              height: 26,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    Icon(icon, size: 22, color: ink),
                    const SizedBox(width: 6),
                    Text(
                      text,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final coffees = leftThisWeek(c.data, DrinkKind.coffee, c.now);
    final cans = leftThisWeek(c.data, DrinkKind.can, c.now);
    void open() => showShop(context, c);
    return Row(
      children: [
        chip(
          Icons.monetization_on_outlined,
          '${c.coins}',
          '${c.coins} coins. Open the shop',
          gold,
          open,
        ),
        const SizedBox(width: 8),
        chip(
          Icons.coffee,
          '$coffees/${pool.coffees}',
          '$coffees of ${pool.coffees} coffees left. Have a drink',
          paper,
          open,
        ),
        const SizedBox(width: 8),
        chip(
          Icons.bolt,
          '$cans/${pool.cans}',
          '$cans of ${pool.cans} energy drinks left. Have a drink',
          paper,
          open,
        ),
      ],
    );
  }
}

class _PlacePicker extends StatelessWidget {
  const _PlacePicker(this.c);
  final PipController c;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: SegmentedButton<Place>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        backgroundColor: paper,
        foregroundColor: ink,
        selectedBackgroundColor: teal,
        selectedForegroundColor: Colors.white,
        side: const BorderSide(color: ink, width: 2),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      ),
      segments: const [
        ButtonSegment(
          value: Place.home,
          label: Text('Home'),
          icon: Icon(Icons.home),
        ),
        ButtonSegment(
          value: Place.out,
          label: Text('Out'),
          icon: Icon(Icons.directions_walk),
        ),
        ButtonSegment(
          value: Place.work,
          label: Text('Work'),
          icon: Icon(Icons.work),
        ),
      ],
      selected: {c.data.place},
      onSelectionChanged: (s) => c.setPlace(s.first),
    ),
  );
}

/// Order tickets: whatever's in progress, plus any pan timers.
class _Tickets extends StatelessWidget {
  const _Tickets(this.c);
  final PipController c;

  @override
  Widget build(BuildContext context) {
    final d = c.data, now = c.now;
    String laundry(Laundry l) => l.step == LaundryStep.drying
        ? 'Drying'
        : l.since!.isAfter(now)
        ? countdown(l.since!.difference(now))
        : 'Ready to hang';
    final tickets = <Widget>[
      for (final t in d.timers)
        _Ticket(
          t.label,
          countdown(t.endsAt.difference(now)),
          hot: !t.endsAt.isAfter(now),
          onClose: () => c.removeTimer(t),
        ),
      if (d.dinner.started && !d.dinner.dishesDone)
        _Ticket('Dinner', switch (d.dinner) {
          Dinner(eaten: true) => 'Dishes left',
          Dinner(leftovers: true) => 'Leftovers',
          Dinner(protein: true) => 'Ready to cook',
          Dinner(plan: 'pantry') => 'Pantry special',
          Dinner(plan: 'shop') => 'Off to the shop',
          _ => 'Needs a plan',
        }),
      if (d.washing.step != LaundryStep.idle)
        _Ticket(
          'Washing',
          laundry(d.washing),
          hot:
              d.washing.step == LaundryStep.running &&
              !d.washing.since!.isAfter(now),
        ),
      if (d.sheets.step != LaundryStep.idle)
        _Ticket(
          'Sheets',
          laundry(d.sheets),
          hot:
              d.sheets.step == LaundryStep.running &&
              !d.sheets.since!.isAfter(now),
        ),
    ];
    if (tickets.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Row(children: tickets),
    );
  }
}

class _Ticket extends StatelessWidget {
  const _Ticket(this.title, this.status, {this.hot = false, this.onClose});
  final String title, status;
  final bool hot;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(right: 8),
    padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
    decoration: BoxDecoration(
      color: hot ? gold : paper,
      border: Border(
        top: BorderSide(color: hot ? orange : teal, width: 6),
        left: const BorderSide(color: ink),
        right: const BorderSide(color: ink),
        bottom: const BorderSide(color: ink),
      ),
    ),
    child: Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
            Text(status),
          ],
        ),
        if (onClose != null)
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close, size: 18),
            tooltip: 'Clear timer',
          ),
      ],
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.line);
  final ChatLine line;

  @override
  Widget build(BuildContext context) => Align(
    alignment: line.fromPip ? Alignment.centerLeft : Alignment.centerRight,
    child: Container(
      margin: EdgeInsets.only(
        bottom: 8,
        left: line.fromPip ? 0 : 60,
        right: line.fromPip ? 60 : 0,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: line.fromPip ? paper : teal,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        line.text,
        style: TextStyle(
          fontSize: 15,
          color: line.fromPip ? ink : Colors.white,
        ),
      ),
    ),
  );
}

class _UndoRow extends StatelessWidget {
  const _UndoRow(this.c);
  final PipController c;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    alignment: WrapAlignment.center,
    children: [
      TextButton.icon(
        onPressed: c.undo,
        icon: const Icon(Icons.undo),
        label: const Text('Undo'),
      ),
      if (c.canSayNotMe)
        TextButton.icon(
          onPressed: c.notMe,
          icon: const Icon(Icons.people_outline),
          label: const Text("Wasn't me"),
        ),
    ],
  );
}

class _PromptCard extends StatelessWidget {
  const _PromptCard(this.c, this.text);
  final PipController c;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = c.prompt;
    return PaperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
          ),
          if (p != null) ...[
            const SizedBox(height: 8),
            if (!p.isQuestion)
              Text(
                '${p.title}  ·  ${p.minutes} min  ·  ${p.coins} coins',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: teal,
                ),
              ),
            const SizedBox(height: 4),
            Text(p.reason, style: const TextStyle(color: faded)),
          ],
        ],
      ),
    );
  }
}

class _ActiveCard extends StatelessWidget {
  const _ActiveCard(this.c);
  final PipController c;

  @override
  Widget build(BuildContext context) {
    final a = c.data.active!;
    final gone = c.now.difference(a.startedAt);
    return PaperCard(
      color: gold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            a.title,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            countdown(gone.isNegative ? Duration.zero : gone),
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
          ),
          Text('Usually about ${a.minutes} minutes'),
        ],
      ),
    );
  }
}

class _MoodRow extends StatelessWidget {
  const _MoodRow(this.c);
  final PipController c;

  @override
  Widget build(BuildContext context) {
    if (c.data.active != null || c.data.place == Place.work) {
      return const SizedBox.shrink();
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        children: [
          PopupMenuButton<int>(
            tooltip: 'Say how long you have',
            color: paper,
            onSelected: (m) => c.setFreeTime(m == 0 ? null : m),
            itemBuilder: (_) => [
              for (final m in const [5, 10, 20, 45])
                PopupMenuItem(value: m, child: Text('$m minutes')),
              if (c.freeMinutes != null)
                const PopupMenuItem(value: 0, child: Text('No hurry')),
            ],
            child: Chip(
              backgroundColor: c.freeMinutes == null ? paper : gold,
              avatar: const Icon(Icons.timer_outlined, size: 18),
              label: Text(
                c.freeMinutes == null
                    ? "I've got…"
                    : '${c.freeMinutes} minutes',
              ),
            ),
          ),
          for (final (label, on, tap) in [
            (
              "I'm knackered",
              c.energy == Energy.low,
              () => c.setEnergy(
                c.energy == Energy.low ? Energy.okay : Energy.low,
              ),
            ),
            (
              'Full of beans',
              c.energy == Energy.high,
              () => c.setEnergy(
                c.energy == Energy.high ? Energy.okay : Energy.high,
              ),
            ),
            ("Brain's full", c.brainFull, c.toggleBrainFull),
          ])
            FilterChip(
              label: Text(label),
              selected: on,
              showCheckmark: false,
              backgroundColor: paper,
              selectedColor: gold,
              onSelected: (_) => tap(),
            ),
        ],
      ),
    );
  }
}
