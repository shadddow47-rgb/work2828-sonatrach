import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/shift_cycle.dart';

class SettingsService extends ChangeNotifier {
  final SharedPreferences prefs;
  SettingsService(this.prefs);

  static const _kStart = 'cycle_start';
  static const _kWork = 'work_days';
  static const _kRest = 'rest_days';
  static const _kStartsRest = 'starts_with_rest';
  static const _kLang = 'language';
  static const _kDark = 'dark_mode';
  static const _kNotif = 'notifications_enabled';
  static const _kUserName = 'user_name';

  DateTime cycleStart = DateTime(2026, 7, 16);
  int workDays = 28;
  int restDays = 28;
  bool startsWithRest = true;
  String language = 'ar';
  bool darkMode = false;
  bool notificationsEnabled = true;
  String userName = 'موظف سوناطراك';

  Future<void> load() async {
    final s = prefs.getString(_kStart);
    if (s != null) cycleStart = DateTime.parse(s);
    workDays = prefs.getInt(_kWork) ?? 28;
    restDays = prefs.getInt(_kRest) ?? 28;
    startsWithRest = prefs.getBool(_kStartsRest) ?? true;
    language = prefs.getString(_kLang) ?? 'ar';
    darkMode = prefs.getBool(_kDark) ?? false;
    notificationsEnabled = prefs.getBool(_kNotif) ?? true;
    userName = prefs.getString(_kUserName) ?? 'موظف سوناطراك';
  }

  ShiftCycle get cycle => ShiftCycle(
        cycleStart: cycleStart,
        workDays: workDays,
        restDays: restDays,
        startsWithRest: startsWithRest,
      );

  Future<void> updateCycle({
    DateTime? start,
    int? work,
    int? rest,
    bool? startsRest,
  }) async {
    if (start != null) cycleStart = start;
    if (work != null) workDays = work;
    if (rest != null) restDays = rest;
    if (startsRest != null) startsWithRest = startsRest;
    await prefs.setString(_kStart, cycleStart.toIso8601String());
    await prefs.setInt(_kWork, workDays);
    await prefs.setInt(_kRest, restDays);
    await prefs.setBool(_kStartsRest, startsWithRest);
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    language = lang;
    await prefs.setString(_kLang, lang);
    notifyListeners();
  }

  Future<void> setDarkMode(bool v) async {
    darkMode = v;
    await prefs.setBool(_kDark, v);
    notifyListeners();
  }

  Future<void> setNotifications(bool v) async {
    notificationsEnabled = v;
    await prefs.setBool(_kNotif, v);
    notifyListeners();
  }

  Future<void> setUserName(String v) async {
    userName = v;
    await prefs.setString(_kUserName, v);
    notifyListeners();
  }
}
