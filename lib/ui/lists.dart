import 'package:flutter/material.dart';

import '../controller.dart';
import '../logic/actions.dart';
import '../logic/days.dart';
import '../model/app_data.dart';
import 'theme.dart';

/// Every TikTokmas video, by stage.
class VideosScreen extends StatelessWidget {
  const VideosScreen(this.c, {super.key});
  final PipController c;

  static const _names = {
    VideoStage.idea: 'Ideas',
    VideoStage.filmed: 'Filmed, needs editing',
    VideoStage.banked: 'Banked and ready',
    VideoStage.posted: 'Posted',
  };

  @override
  Widget build(BuildContext context) {
    final d = c.data;
    final to = daysToTikTokmas(c.now);
    final banked =
        videosAt(d, VideoStage.banked) +
        (c.now.month == 12 ? videosAt(d, VideoStage.posted) : 0);
    return Scaffold(
      appBar: AppBar(title: const Text('TikTokmas')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: orange,
        foregroundColor: ink,
        icon: const Icon(Icons.lightbulb_outline),
        label: const Text('New idea'),
        onPressed: () async {
          final t = await askText(
            context,
            "What's the idea?",
            hint: 'Christmas beans',
          );
          if (t != null && t.trim().isNotEmpty) c.addIdea(t);
        },
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          PaperCard(
            color: gold,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  to == 0 ? "It's TikTokmas!" : '$to days to go',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text('$banked of ${d.settings.videoTarget} videos ready'),
              ],
            ),
          ),
          for (final s in VideoStage.values)
            if (videosAt(d, s) > 0) ...[
              Padding(
                padding: const EdgeInsets.only(top: 18, bottom: 4),
                child: Text(
                  _names[s]!,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              for (final v in d.videos.where((v) => v.stage == s))
                Card(
                  color: paper,
                  child: ListTile(
                    title: Text(v.title),
                    trailing: PopupMenuButton<VideoStage>(
                      tooltip: 'Move or remove',
                      onSelected: (to) => c.change((_) => v.stage = to),
                      itemBuilder: (_) => [
                        for (final to in VideoStage.values)
                          if (to != s)
                            PopupMenuItem(
                              value: to,
                              child: Text('Move to ${to.name}'),
                            ),
                        PopupMenuItem(
                          onTap: () async {
                            final t = await askText(
                              context,
                              'Rename it',
                              hint: 'What is it called?',
                              text: v.title,
                            );
                            if (t != null && t.trim().isNotEmpty) {
                              c.change((_) => v.title = t.trim());
                            }
                          },
                          child: const Text('Rename'),
                        ),
                        PopupMenuItem(
                          onTap: () => c.change((d) => d.videos.remove(v)),
                          child: const Text('Remove'),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          if (d.videos.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                "No ideas yet. Bad ones count, that's where good ones come from.",
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

class ShoppingScreen extends StatefulWidget {
  const ShoppingScreen(this.c, {super.key});
  final PipController c;

  @override
  State<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends State<ShoppingScreen> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add() {
    final t = _text.text.trim();
    if (t.isEmpty) return;
    widget.c.change((d) => d.shopping.add(ShopItem(t)));
    _text.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.c.data.shopping;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping'),
        actions: [
          if (list.any((s) => s.got))
            TextButton(
              onPressed: () =>
                  widget.c.change((d) => d.shopping.removeWhere((s) => s.got)),
              child: const Text('Clear ticked'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _text,
              focusNode: _focus,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _add(),
              decoration: InputDecoration(
                hintText: 'Eggs',
                suffixIcon: IconButton(
                  onPressed: _add,
                  icon: const Icon(Icons.add_circle, color: teal),
                  tooltip: 'Add',
                ),
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('Nothing on the list.'))
                : ListView(
                    children: [
                      for (final s in list)
                        CheckboxListTile(
                          value: s.got,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            s.name,
                            style: TextStyle(
                              fontSize: 18,
                              decoration: s.got
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: s.got ? faded : ink,
                            ),
                          ),
                          onChanged: (v) =>
                              widget.c.change((_) => s.got = v ?? false),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
