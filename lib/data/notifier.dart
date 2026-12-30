import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class Reminder {
  const Reminder(this.id, this.at, this.title, this.body);
  final int id;
  final DateTime at;
  final String title;
  final String body;
}

/// Something that can make the phone go ding. Swapped out in tests.
abstract class Notifier {
  /// Makes the scheduled reminders exactly [reminders].
  Future<void> sync(List<Reminder> reminders);
}

class PhoneNotifier implements Notifier {
  PhoneNotifier({bool askPermission = true}) : _asked = !askPermission;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _asked;
  Future<void> _queue = Future.value();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'timers',
      'Timers',
      channelDescription: 'Pan timers and the washing machine finishing',
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
    ),
  );

  @override
  Future<void> sync(List<Reminder> reminders) =>
      _queue = _queue.then((_) => _sync(reminders)).catchError((Object e) {
        debugPrint('Reminders failed: $e');
      });

  Future<void> _sync(List<Reminder> reminders) async {
    if (!_ready) {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
        ),
      );
      _ready = true;
    }
    await _plugin.cancelAllPendingNotifications();
    final due = reminders.where((r) => r.at.isAfter(DateTime.now())).toList();
    if (due.isEmpty) return;
    if (!_asked) {
      _asked = true;
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }
    for (final r in due) {
      await _plugin.zonedSchedule(
        id: r.id,
        title: r.title,
        body: r.body,
        // An exact moment, so UTC is fine and no time zone lookup is needed.
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }
}
