enum DayStatus { work, rest, holiday }

class DayInfo {
  final DateTime date;
  final DayStatus status;
  final int dayIndex;
  final int phaseLength;
  final String? holidayName;

  const DayInfo({
    required this.date,
    required this.status,
    required this.dayIndex,
    required this.phaseLength,
    this.holidayName,
  });

  bool get isWork => status == DayStatus.work;
  bool get isRest => status == DayStatus.rest;
  bool get isHoliday => status == DayStatus.holiday;
}

class ShiftCycle {
  final DateTime cycleStart;
  final int workDays;
  final int restDays;
  final bool startsWithRest;

  const ShiftCycle({
    required this.cycleStart,
    this.workDays = 28,
    this.restDays = 28,
    this.startsWithRest = true,
  });

  int get cycleLength => workDays + restDays;

  /// Compute the status of a given date using modular arithmetic.
  DayInfo statusFor(DateTime date) {
    final start = DateTime(cycleStart.year, cycleStart.month, cycleStart.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = d.difference(start).inDays;
    int mod = diff % cycleLength;
    if (mod < 0) mod += cycleLength;

    if (startsWithRest) {
      if (mod < restDays) {
        return DayInfo(
          date: d,
          status: DayStatus.rest,
          dayIndex: mod + 1,
          phaseLength: restDays,
        );
      } else {
        return DayInfo(
          date: d,
          status: DayStatus.work,
          dayIndex: mod - restDays + 1,
          phaseLength: workDays,
        );
      }
    } else {
      if (mod < workDays) {
        return DayInfo(
          date: d,
          status: DayStatus.work,
          dayIndex: mod + 1,
          phaseLength: workDays,
        );
      } else {
        return DayInfo(
          date: d,
          status: DayStatus.rest,
          dayIndex: mod - workDays + 1,
          phaseLength: restDays,
        );
      }
    }
  }

  DateTime currentPhaseEnd(DateTime date) {
    final info = statusFor(date);
    final remaining = info.phaseLength - info.dayIndex;
    return date.add(Duration(days: remaining));
  }

  DateTime currentPhaseStart(DateTime date) {
    final info = statusFor(date);
    return date.subtract(Duration(days: info.dayIndex - 1));
  }

  int remainingDays(DateTime date) {
    final info = statusFor(date);
    return info.phaseLength - info.dayIndex + 1;
  }

  DateTime nextPhaseStart(DateTime date) {
    return currentPhaseEnd(date).add(const Duration(days: 1));
  }
}
