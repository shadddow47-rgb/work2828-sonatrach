import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/event.dart';
import '../services/database_service.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';
import '../widgets/developer_footer.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  List<UserEvent> _personal = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final e = await DatabaseService.instance.allEvents();
    setState(() => _personal = e);
  }

  Future<void> _addEvent(BuildContext context, bool isAr) async {
    final titleCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    DateTime date = DateTime.now();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) => Padding(
        padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(isAr ? 'إضافة مناسبة' : 'Nouvel événement',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: isAr ? 'العنوان' : 'Titre',
                  prefixIcon: const Icon(Icons.title, color: AppTheme.primaryOrange),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                decoration: InputDecoration(
                  labelText: isAr ? 'ملاحظة' : 'Note',
                  prefixIcon: const Icon(Icons.note, color: AppTheme.primaryOrange),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                tileColor: AppTheme.paleOrange,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: const Icon(Icons.date_range, color: AppTheme.primaryOrange),
                title: Text(DateFormat('d MMMM yyyy', isAr ? 'ar' : 'fr_FR').format(date)),
                trailing: const Icon(Icons.edit, color: AppTheme.deepOrange),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx, initialDate: date,
                    firstDate: DateTime(2020), lastDate: DateTime(2050),
                  );
                  if (picked != null) setSt(() => date = picked);
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () async {
                  if (titleCtrl.text.trim().isEmpty) return;
                  await DatabaseService.instance.insertEvent(UserEvent(
                    date: date,
                    titleAr: titleCtrl.text.trim(),
                    titleFr: titleCtrl.text.trim(),
                    note: noteCtrl.text.trim(),
                    type: 'personal',
                  ));
                  if (mounted) Navigator.pop(ctx);
                  _load();
                },
                icon: const Icon(Icons.save),
                label: Text(isAr ? 'حفظ المناسبة' : 'Enregistrer'),
              ),
            ]),
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService>();
    final isAr = settings.language == 'ar';
    final year = DateTime.now().year;
    final nationals = AlgerianHolidays.forYear(year);
    final df = DateFormat('EEEE d MMMM', isAr ? 'ar' : 'fr_FR');

    return Scaffold(
      appBar: AppBar(
        title: Text(isAr ? 'المناسبات' : 'Événements',
            style: const TextStyle(fontWeight: FontWeight.w900)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addEvent(context, isAr),
        icon: const Icon(Icons.add),
        label: Text(isAr ? 'إضافة' : 'Ajouter'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        children: [
          _sectionTitle(isAr ? '🇩🇿 مناسبات وطنية $year' : '🇩🇿 Fêtes nationales $year'),
          ...nationals.map((e) => Card(
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(color: AppTheme.paleOrange, shape: BoxShape.circle),
                    child: const Icon(Icons.flag, color: AppTheme.primaryOrange),
                  ),
                  title: Text(isAr ? e.titleAr : e.titleFr,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(df.format(e.date)),
                ),
              )),
          const SizedBox(height: 16),
          _sectionTitle(isAr ? '⭐ مناسبات شخصية' : '⭐ Événements personnels'),
          if (_personal.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  const Icon(Icons.event_available, size: 48, color: AppTheme.lightOrange),
                  const SizedBox(height: 8),
                  Text(isAr ? 'لا توجد مناسبات شخصية بعد' : "Aucun événement personnel",
                      style: const TextStyle(color: AppTheme.grayText)),
                ]),
              ),
            )
          else
            ..._personal.map((e) => Card(
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(color: AppTheme.holidayYellowLight, shape: BoxShape.circle),
                      child: const Icon(Icons.star, color: AppTheme.holidayYellow),
                    ),
                    title: Text(isAr ? e.titleAr : e.titleFr,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(df.format(e.date)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppTheme.restRed),
                      onPressed: () async {
                        await DatabaseService.instance.deleteEvent(e.id!);
                        _load();
                      },
                    ),
                  ),
                )),
          const SizedBox(height: 80),
          const DeveloperFooter(),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(t,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppTheme.deepOrange)),
      );
}
