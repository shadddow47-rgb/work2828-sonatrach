import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/event.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _db;

  Future<void> init() async {
    if (_db != null) return;
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'work2828.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, v) async {
        await db.execute('''
          CREATE TABLE events(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            title_ar TEXT NOT NULL,
            title_fr TEXT NOT NULL,
            type TEXT NOT NULL,
            note TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertEvent(UserEvent e) async {
    return await _db!.insert('events', e.toMap());
  }

  Future<int> deleteEvent(int id) async {
    return await _db!.delete('events', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<UserEvent>> eventsForMonth(int year, int month) async {
    final start = DateTime(year, month, 1).toIso8601String();
    final end = DateTime(year, month + 1, 1).toIso8601String();
    final rows = await _db!
        .query('events', where: 'date >= ? AND date < ?', whereArgs: [start, end], orderBy: 'date ASC');
    return rows.map(UserEvent.fromMap).toList();
  }

  Future<List<UserEvent>> allEvents() async {
    final rows = await _db!.query('events', orderBy: 'date ASC');
    return rows.map(UserEvent.fromMap).toList();
  }
}
