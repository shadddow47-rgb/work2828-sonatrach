import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/event.dart';
import '../models/shift_cycle.dart';
import '../services/database_service.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focused = DateTime.now();
  DateTime _selected = DateTime.now();
  CalendarFormat _format = CalendarFormat.month;
  List<UserEvent> _monthEvents = [];

  @override
  void initState() {
    super.initState();
    _loadMonth();
  }

  Future<void> _loadMonth() async {
    final list = await DatabaseService.instance.eventsForMonth(_focused.year, _focused.month);
    final holidays = AlgerianHolidays.forYear(_focused.year)
        .where((e) => e.date.month == _focused.month)
        .toList();
    setState(() => _monthEvents = [...holidays, ...list]);
  }

  List<UserEvent> _eventsForDay(DateTime d) => _monthEvents
      .where((e) => e.date.year == d.year && e.date.month == d.month && e.date.day == d.day)
      .toList();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService>();
    final isAr = settings.language == 'ar';
    final cycle = settings.cycle;
    final locale = isAr ? 'ar' : 'fr_FR';
    final df = DateFormat('EEEE d MMMM yyyy', locale);
    final selInfo = cycle.statusFor(_selected);
    final selEvents = _eventsForDay(_selected);
    final selColor = selInfo.isWork ? AppTheme.workGreen : AppTheme.restRed;

    return Scaffold(
      appBar: AppBar(
        title: Text(isAr ? 'التقويم' : 'Calendrier',
            style: const TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: TableCalendar<UserEvent>(
                firstDay: DateTime(2020),
                lastDay: DateTime(2050),
                focusedDay: _focused,
                selectedDayPredicate: (d) => isSameDay(d, _selected),
                calendarFormat: _format,
                locale: locale,
                startingDayOfWeek: StartingDayOfWeek.saturday,
                eventLoader: _eventsForDay,
                onFormatChanged: (f) => setState(() => _format = f),
                onPageChanged: (d) {
                  _focused = d;
                  _loadMonth();
                },
                onDaySelected: (sel, foc) => setState(() {
                  _selected = sel;
                  _focused = foc;
                }),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: true,
                  titleCentered: true,
                  formatButtonDecoration: BoxDecoration(
                    color: AppTheme.paleOrange,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  formatButtonTextStyle: TextStyle(color: AppTheme.deepOrange, fontWeight: FontWeight.w700),
                  titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  leftChevronIcon: Icon(Icons.chevron_left, color: AppTheme.primaryOrange),
                  rightChevronIcon: Icon(Icons.chevron_right, color: AppTheme.primaryOrange),
                ),
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle: TextStyle(color: AppTheme.deepOrange, fontWeight: FontWeight.w700),
                  weekendStyle: TextStyle(color: AppTheme.primaryOrange, fontWeight: FontWeight.w700),
                ),
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, _) => _dayCell(day, cycle),
                  todayBuilder: (context, day, _) => _dayCell(day, cycle, isToday: true),
                  selectedBuilder: (context, day, _) => _dayCell(day, cycle, isSelected: true),
                  outsideBuilder: (context, day, _) => _dayCell(day, cycle, isOutside: true),
                  markerBuilder: (context, day, events) {
                    if (events.isEmpty) return null;
                    return Positioned(
                      bottom: 3,
                      child: Container(
                        width: 6, height: 6,
                        decoration: const BoxDecoration(
                          color: AppTheme.holidayYellow,
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _legend(AppTheme.workGreen, isAr ? 'عمل' : 'Travail'),
                _legend(AppTheme.restRed, isAr ? 'عطلة' : 'Repos'),
                _legend(AppTheme.holidayYellow, isAr ? 'مناسبة' : 'Fête'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(df.format(_selected),
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: selColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: selColor),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(selInfo.isWork ? Icons.work_rounded : Icons.beach_access_rounded, color: selColor),
                            const SizedBox(width: 8),
                            Text(
                              selInfo.isWork
                                  ? (isAr ? '🟢 يوم عمل' : '🟢 Journée de travail')
                                  : (isAr ? '🔴 يوم عطلة' : '🔴 Journée de repos'),
                              style: TextStyle(color: selColor, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isAr ? 'اليوم ${selInfo.dayIndex} من ${selInfo.phaseLength}'
                            : 'Jour ${selInfo.dayIndex} sur ${selInfo.phaseLength}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.grayText, fontWeight: FontWeight.w600),
                      ),
                      if (selEvents.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        const Divider(),
                        const SizedBox(height: 8),
                        Text(isAr ? 'المناسبات:' : 'Événements :',
                            style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.deepOrange)),
                        const SizedBox(height: 6),
                        ...selEvents.map((e) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  const Icon(Icons.celebration, color: AppTheme.holidayYellow, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(isAr ? e.titleAr : e.titleFr,
                                        style: const TextStyle(fontWeight: FontWeight.w600)),
                                  ),
                                ],
                              ),
                            )),
                      ],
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

  Widget _legend(Color c, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 14, height: 14, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      );

  Widget _dayCell(DateTime day, ShiftCycle cycle,
      {bool isToday = false, bool isSelected = false, bool isOutside = false}) {
    final info = cycle.statusFor(day);
    final hasEvent = _eventsForDay(day).isNotEmpty;
    Color bg, fg;
    if (info.isWork) {
      bg = AppTheme.workGreenLight; fg = AppTheme.workGreen;
    } else {
      bg = AppTheme.restRedLight; fg = AppTheme.restRed;
    }
    if (hasEvent) {
      bg = AppTheme.holidayYellowLight;
      fg = const Color(0xFFF57F17);
    }
    if (isOutside) {
      bg = bg.withOpacity(0.3);
      fg = fg.withOpacity(0.4);
    }
    return Container(
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: isSelected
            ? Border.all(color: AppTheme.primaryOrange, width: 2.5)
            : isToday
                ? Border.all(color: AppTheme.deepOrange, width: 2)
                : null,
      ),
      alignment: Alignment.center,
      child: Text('${day.day}',
          style: TextStyle(
            color: fg,
            fontWeight: isSelected || isToday ? FontWeight.w900 : FontWeight.w600,
            fontSize: 14,
          )),
    );
  }
}
