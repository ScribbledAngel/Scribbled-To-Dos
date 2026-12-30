// Checks that timers work in a real release build on a phone:
//   flutter build apk --release -t tool/ding_check.dart
// It sets one timer for 15 seconds' time and never opens your saved data.
import 'package:flutter/material.dart';
import 'package:scribbled_todos/data/notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PhoneNotifier(askPermission: false).sync([
    Reminder(999, DateTime.now().add(const Duration(seconds: 15)), 'Ding!', 'Timers work.'),
  ]);
  debugPrint('ding check: timer set');
  runApp(const ColoredBox(color: Colors.amber));
}
