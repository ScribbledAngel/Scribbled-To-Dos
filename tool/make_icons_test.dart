// Draws the launcher icon from Pip's artwork. Run after changing Pip:
//   flutter test tool/make_icons_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scribbled_todos/controller.dart';
import 'package:scribbled_todos/ui/pip.dart';

const _res = 'android/app/src/main/res';

Future<void> _png(
  String path,
  int px,
  void Function(Canvas, double) draw,
) async {
  final rec = ui.PictureRecorder();
  draw(Canvas(rec), px.toDouble());
  final img = await rec.endRecording().toImage(px, px);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(data!.buffer.asUint8List());
}

void _pip(Canvas c, double px, double share, [Mood mood = Mood.cheeky]) {
  final h = px * share;
  c
    ..save()
    ..translate((px - h) / 2, (px - h) / 2);
  PipPainter(mood: mood).paint(c, Size(h, h));
  c.restore();
}

void main() {
  testWidgets('icons', (tester) async {
    await tester.runAsync(() async {
      for (final (name, k) in [
        ('mdpi', 1.0),
        ('hdpi', 1.5),
        ('xhdpi', 2.0),
        ('xxhdpi', 3.0),
        ('xxxhdpi', 4.0),
      ]) {
        await _png('$_res/mipmap-$name/ic_launcher.png', (48 * k).round(), (
          c,
          px,
        ) {
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(0, 0, px, px),
              Radius.circular(px * .22),
            ),
            Paint()..color = const Color(0xFFFFC53D),
          );
          _pip(c, px, .88);
        });
        await _png(
          '$_res/mipmap-$name/ic_launcher_foreground.png',
          (108 * k).round(),
          (c, px) => _pip(c, px, .58),
        );
      }
      final sheet = Platform.environment['PIP_SHEET'];
      if (sheet != null) {
        await _png(sheet, 800, (c, px) {
          c.drawColor(const Color(0xFFFFF3DA), BlendMode.src);
          for (final m in Mood.values) {
            c
              ..save()
              ..translate(400.0 * (m.index % 2), 400.0 * (m.index ~/ 2));
            _pip(c, 400, .92, m);
            c.restore();
          }
        });
      }
    });
  });
}
