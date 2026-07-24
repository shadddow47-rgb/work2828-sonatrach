class UserEvent {
  final int? id;
  final DateTime date;
  final String titleAr;
  final String titleFr;
  final String type;
  final String? note;

  UserEvent({
    this.id,
    required this.date,
    required this.titleAr,
    required this.titleFr,
    this.type = 'personal',
    this.note,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'date': date.toIso8601String(),
        'title_ar': titleAr,
        'title_fr': titleFr,
        'type': type,
        'note': note,
      };

  factory UserEvent.fromMap(Map<String, dynamic> m) => UserEvent(
        id: m['id'] as int?,
        date: DateTime.parse(m['date'] as String),
        titleAr: m['title_ar'] as String,
        titleFr: m['title_fr'] as String,
        type: (m['type'] as String?) ?? 'personal',
        note: m['note'] as String?,
      );
}

class AlgerianHolidays {
  static List<UserEvent> forYear(int year) {
    return [
      UserEvent(
        date: DateTime(year, 1, 1),
        titleAr: 'رأس السنة الميلادية',
        titleFr: 'Nouvel An',
        type: 'national',
      ),
      UserEvent(
        date: DateTime(year, 1, 12),
        titleAr: 'رأس السنة الأمازيغية (يناير)',
        titleFr: 'Nouvel An Amazigh (Yennayer)',
        type: 'national',
      ),
      UserEvent(
        date: DateTime(year, 5, 1),
        titleAr: 'عيد العمال',
        titleFr: 'Fête du Travail',
        type: 'national',
      ),
      UserEvent(
        date: DateTime(year, 7, 5),
        titleAr: 'عيد الاستقلال',
        titleFr: "Fête de l'Indépendance",
        type: 'national',
      ),
      UserEvent(
        date: DateTime(year, 11, 1),
        titleAr: 'عيد الثورة',
        titleFr: 'Fête de la Révolution',
        type: 'national',
      ),
    ];
  }
}
