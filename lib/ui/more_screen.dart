import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../controller.dart';
import '../logic/actions.dart';
import '../logic/activities.dart';
import '../logic/days.dart';
import '../logic/drinks.dart';
import '../model/app_data.dart';
import 'theme.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen(this.c, {super.key});
  final PipController c;

  @override
  Widget build(BuildContext context) {
    final d = c.data, s = d.settings;
    final pool = nextPool(d, c.now);
    final changing =
        pool.coffees != poolFor(d, c.now).coffees ||
        pool.cans != poolFor(d, c.now).cans;
    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          const _Head('How cheeky is Pip?'),
          SegmentedButton<Cheek>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: Cheek.polite, label: Text('Polite')),
              ButtonSegment(value: Cheek.cheeky, label: Text('Cheeky')),
              ButtonSegment(value: Cheek.gordon, label: Text('Gordon')),
            ],
            selected: {s.cheek},
            onSelectionChanged: (v) =>
                c.change((d) => d.settings.cheek = v.first),
          ),
          const _Head('Drinks'),
          _Stepper(
            'Coffees a week',
            pool.coffees,
            0,
            21,
            (v) => c.change(
              (d) => setNextPool(d, c.now, coffees: v, cans: pool.cans),
            ),
          ),
          _Stepper(
            'Energy drinks a week',
            pool.cans,
            0,
            14,
            (v) => c.change(
              (d) => setNextPool(d, c.now, coffees: pool.coffees, cans: v),
            ),
          ),
          Text(
            changing
                ? 'Your new numbers start on Monday.'
                : 'Changes start on Monday.',
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('First coffee of the week is free'),
            subtitle: const Text('It still comes out of the pool.'),
            value: s.firstCoffeeFree,
            onChanged: (v) => c.change((d) => d.settings.firstCoffeeFree = v),
          ),
          _Stepper(
            'Raise an eyebrow after',
            s.cutOffHour,
            10,
            22,
            (v) => c.change((d) => d.settings.cutOffHour = v),
            show: (v) => '${v > 12 ? v - 12 : v}${v < 12 ? 'am' : 'pm'}',
          ),
          const _Head('House'),
          _Stepper(
            'Wash takes',
            s.washMinutes,
            15,
            240,
            (v) => c.change((d) => d.settings.washMinutes = v),
            by: 15,
            show: (v) => '$v min',
          ),
          _Stepper(
            'TikTokmas videos',
            s.videoTarget,
            1,
            31,
            (v) => c.change((d) => d.settings.videoTarget = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Summer is in December'),
            subtitle: const Text('Sets the garden seasons.'),
            value: s.southern,
            onChanged: (v) => c.change((d) => d.settings.southern = v),
          ),
          const _Head('Parts of life'),
          const Text('Switch one off for a quieter Pip.'),
          for (final a in Area.values)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(a.label),
              value: !d.areasOff.contains(a),
              onChanged: (v) =>
                  c.change((d) => v ? d.areasOff.remove(a) : d.areasOff.add(a)),
            ),
          const _Head('Things Pip knows about'),
          const Text("Switch off anything that isn't yours to do."),
          for (final g in {
            for (final a in activities)
              if (a.gap != null) a.group,
          }) ...[
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                g,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: teal,
                ),
              ),
            ),
            for (final a in activities.where(
              (a) => a.group == g && a.gap != null,
            ))
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(a.title),
                subtitle: Text(_when(a)),
                value: !d.switchedOff.contains(a.id),
                onChanged: (v) => c.change(
                  (d) =>
                      v ? d.switchedOff.remove(a.id) : d.switchedOff.add(a.id),
                ),
              ),
          ],
          const _Head('Backup'),
          const Text(
            'Everything stays on this phone, so save a copy now and then.',
          ),
          const SizedBox(height: 10),
          ChunkyButton(
            'Save a backup',
            icon: Icons.ios_share,
            onTap: () => _export(context),
          ),
          const SizedBox(height: 8),
          ChunkyButton(
            'Load a backup',
            icon: Icons.download,
            onTap: () => _import(context),
          ),
        ],
      ),
    );
  }

  String _when(Activity a) {
    final gap = gapFor(c.data, a, c.now);
    final last = lastDone(c.data, a.id);
    final days = last == null ? null : daysBetween(last, c.now).floor();
    final every = gap == null
        ? 'Out of season'
        : gap < 1.5
        ? 'About every day'
        : 'About every ${gap.round()} days';
    return days == null
        ? every
        : '$every. Last: ${days == 0
              ? 'today'
              : days == 1
              ? 'yesterday'
              : '$days days ago'}';
  }

  Future<void> _export(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final n = c.now;
    String two(int v) => v.toString().padLeft(2, '0');
    final name = 'pip-backup-${n.year}-${two(n.month)}-${two(n.day)}.json';
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              utf8.encode(jsonEncode(c.data.toJson())),
              mimeType: 'application/json',
              name: name,
            ),
          ],
          fileNameOverrides: [name],
        ),
      );
    } catch (e) {
      debugPrint('Backup failed: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text("I couldn't make the backup.")),
      );
    }
  }

  Future<void> _import(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    void say(String t) => messenger.showSnackBar(SnackBar(content: Text(t)));
    try {
      final f = await FilePicker.pickFile();
      if (f == null) return;
      final json = jsonDecode(utf8.decode(await f.readAsBytes()));
      if (json is! Map<String, dynamic>) {
        throw const FormatException("That isn't a Pip backup.");
      }
      final data = AppData.fromJson(json);
      if (!context.mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: paper,
          title: const Text('Replace everything?'),
          content: Text(
            'The backup has ${data.log.length} things done and '
            '${data.drinks.length} drinks. It replaces what\'s on this phone now, '
            "and that can't be undone.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep mine'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Replace'),
            ),
          ],
        ),
      );
      if (ok != true) return;
      await c.replaceAll(data);
      say('Backup loaded.');
    } on FormatException catch (e) {
      say(
        e.message.startsWith('That') ? e.message : "That isn't a Pip backup.",
      );
    } catch (e) {
      debugPrint('Restore failed: $e');
      say("I couldn't load that. Nothing has changed.");
    }
  }
}

class _Head extends StatelessWidget {
  const _Head(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
    ),
  );
}

class _Stepper extends StatelessWidget {
  const _Stepper(
    this.label,
    this.value,
    this.min,
    this.max,
    this.onChange, {
    this.by = 1,
    this.show,
  });

  final String label;
  final int value, min, max, by;
  final void Function(int) onChange;
  final String Function(int)? show;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
      IconButton(
        onPressed: value - by >= min ? () => onChange(value - by) : null,
        icon: const Icon(Icons.remove_circle_outline),
        tooltip: 'Less: $label',
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 52),
        child: Text(
          show?.call(value) ?? '$value',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
        ),
      ),
      IconButton(
        onPressed: value + by <= max ? () => onChange(value + by) : null,
        icon: const Icon(Icons.add_circle_outline),
        tooltip: 'More: $label',
      ),
    ],
  );
}
