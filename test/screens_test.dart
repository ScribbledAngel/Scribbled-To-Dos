import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scribbled_todos/main.dart';
import 'package:scribbled_todos/ui/theme.dart';

import 'helpers.dart';

void main() {
  Future<Rig> show(
    WidgetTester tester,
    DateTime t, {
    Size size = const Size(412, 915),
    double text = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final r = Rig(t);
    await tester.pumpWidget(
      MaterialApp(
        theme: pipTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(text),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: Shell(r.c),
      ),
    );
    await tester.pump();
    return r;
  }

  final evening = DateTime(2027, 1, 5, 17, 40);

  testWidgets('answers dinner by tapping', (tester) async {
    final r = await show(tester, evening);
    await tester.tap(find.text('No'));
    await tester.pump();
    await tester.tap(find.text('Yes'));
    await tester.pump();
    await tester.tap(find.text('Doing it'));
    await tester.pump();
    expect(find.text('Cook dinner'), findsOneWidget);
    await tester.tap(find.text('5 min'));
    await tester.pump();
    expect(r.c.data.timers, hasLength(1));
    await tester.tap(find.text('Done!'));
    await tester.pump();
    expect(r.c.coins, 20);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(r.c.coins, 0);
  });

  testWidgets('has a coffee', (tester) async {
    final r = await show(tester, evening);
    await tester.tap(find.byIcon(Icons.coffee));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Have it, free').first);
    await tester.pumpAndSettle();
    expect(find.text('4/5'), findsOneWidget);
    expect(r.c.data.drinks, hasLength(1));
  });

  testWidgets('makes up a reward and buys it', (tester) async {
    final r = await show(tester, evening);
    done(r.c.data, 'cook', evening, coins: 60);
    await tester.tap(find.byIcon(Icons.monetization_on_outlined));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Add a reward'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Add a reward'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Bath and a book');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(r.c.data.rewards.last.name, 'Bath and a book');
    expect(r.c.data.rewards.last.price, 50);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('buy Bath and a book')),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const ValueKey('buy Bath and a book')));
    await tester.pumpAndSettle();
    expect(r.c.coins, 10);
    expect(r.c.data.purchases.single.name, 'Bath and a book');
  });

  testWidgets('shopping list adds and ticks', (tester) async {
    final r = await show(tester, evening);
    await tester.tap(find.text('Shopping'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Eggs');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    expect(r.c.data.shopping.single.got, isTrue);
  });

  for (final (size, text) in [
    (const Size(412, 915), 1.0),
    (const Size(360, 640), 1.0),
    (const Size(360, 640), 1.6),
  ]) {
    testWidgets('every tab fits at $size, text x$text', (tester) async {
      final r = await show(tester, evening, size: size, text: text);
      r.c
        ..addIdea(
          'A really quite long idea about beans, tinsel and one brave snail',
        )
        ..addTimer(5);
      for (final tab in ['Now', 'TikTokmas', 'Shopping', 'More']) {
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(tab),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: tab);
      }
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }
}
