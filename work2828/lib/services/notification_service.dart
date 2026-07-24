import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/shift_cycle.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
  }

  static Future<void> cancelAll() async => _plugin.cancelAll();

  static Future<void> scheduleShiftReminders(ShiftCycle cycle) async {
    await cancelAll();
    final now = DateTime.now();
    for (int i = 0; i < 6; i++) {
      final ref = DateTime(now.year, now.month, now.day)
          .add(Duration(days: i * cycle.cycleLength));
      final nextStart = cycle.nextPhaseStart(ref);
      final info = cycle.statusFor(nextStart);
      final reminderDate = nextStart.subtract(const Duration(days: 3));
      if (reminderDate.isAfter(now)) {
        final title = info.status == DayStatus.work
            ? 'استعد للعودة للعمل 💼'
            : 'اقتربت العطلة 🎉';
        final body = info.status == DayStatus.work
            ? 'بعد 3 أيام تنتهي عطلتك وتبدأ فترة العمل.'
            : 'بعد 3 أيام تبدأ عطلتك ${cycle.restDays} يوم.';
        await _schedule(i * 10 + 1, title, body, reminderDate);
      }
      final dayBefore = nextStart.subtract(const Duration(days: 1));
      if (dayBefore.isAfter(now)) {
        final title = info.status == DayStatus.work
            ? 'غدًا العودة إلى العمل'
            : 'غدًا تبدأ عطلتك';
        await _schedule(i * 10 + 2, title, 'استعد ليوم غد.', dayBefore);
      }
    }
  }

  static Future<void> _schedule(
      int id, String title, String body, DateTime date) async {
    final scheduled = tz.TZDateTime(tz.local, date.year, date.month, date.day, 9, 0);
    await _plugin.zonedSchedule(
      id, title, body, scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'shift_channel',
          'Shift Reminders',
          channelDescription: 'Reminders for 28/28 shift transitions',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
