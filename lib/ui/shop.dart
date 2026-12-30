import 'package:flutter/material.dart';

import '../controller.dart';
import '../logic/drinks.dart';
import '../model/app_data.dart';
import 'theme.dart';

/// Pip's shop: this week's drinks, and whatever treats you've made up.
void showShop(BuildContext context, PipController c) =>
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: cream,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) =>
          ListenableBuilder(listenable: c, builder: (_, _) => _Shop(c)),
    );

class _Shop extends StatelessWidget {
  const _Shop(this.c);
  final PipController c;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Pip's shop",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          Text('You have ${c.coins} coins. They never expire.'),
          const SizedBox(height: 12),
          _drink(context, DrinkKind.coffee, Icons.coffee, 'Coffee'),
          _drink(context, DrinkKind.can, Icons.bolt, 'Energy drink'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Treats',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
          ),
          for (final r in c.data.rewards) _reward(context, r),
          ChunkyButton(
            'Add a reward',
            icon: Icons.add,
            onTap: () => _add(context),
          ),
        ],
      ),
    ),
  );

  Widget _drink(
    BuildContext context,
    DrinkKind kind,
    IconData icon,
    String name,
  ) {
    final left = leftThisWeek(c.data, kind, c.now);
    final price = priceOf(c.data, kind, c.now);
    final can = canBuy(c.data, kind, c.now);
    final note = left == 0
        ? 'None left until Monday'
        : price == 0
        ? '$left left. The first one each week is free'
        : can
        ? '$left left this week'
        : '$left left. ${price - c.coins} more coins to go';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PaperCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 34),
                const SizedBox(width: 12),
                Expanded(child: _text(name, note)),
              ],
            ),
            const SizedBox(height: 10),
            ChunkyButton(
              can
                  ? (price == 0 ? 'Have it, free' : 'Have it for $price coins')
                  : 'Had one anyway',
              color: can ? orange : paper,
              onTap: () {
                Navigator.pop(context);
                c.drink(kind);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _reward(BuildContext context, Reward r) {
    final short = r.price - c.coins;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PaperCard(
        child: Row(
          children: [
            Expanded(
              child: _text(
                r.name,
                short > 0 ? '$short more coins to go' : 'You can have this',
              ),
            ),
            IconButton(
              tooltip: 'Remove ${r.name}',
              icon: const Icon(Icons.close, size: 18, color: faded),
              onPressed: () => c.change((d) => d.rewards.remove(r)),
            ),
            ChunkyButton(
              '${r.price}',
              key: ValueKey('buy ${r.name}'),
              icon: Icons.monetization_on_outlined,
              color: gold,
              onTap: short > 0
                  ? null
                  : () {
                      Navigator.pop(context);
                      c.buy(r);
                    },
            ),
          ],
        ),
      ),
    );
  }

  Widget _text(String title, String note) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
      ),
      Text(note),
    ],
  );

  Future<void> _add(BuildContext context) async {
    final name = TextEditingController();
    var price = 50;
    final r = await showDialog<Reward>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
          backgroundColor: paper,
          title: const Text('New reward'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Bath and a book',
                  ),
                ),
                Slider(
                  value: price.toDouble(),
                  min: 10,
                  max: 300,
                  divisions: 29,
                  label: '$price',
                  onChanged: (v) => set(() => price = v.round()),
                ),
                Text(
                  '$price coins',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final n = name.text.trim();
                if (n.isNotEmpty) {
                  Navigator.pop(context, Reward(name: n, price: price));
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (r != null) c.change((d) => d.rewards.add(r));
  }
}
