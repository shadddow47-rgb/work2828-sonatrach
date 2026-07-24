import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/pdf_service.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';
import '../widgets/developer_footer.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService>();
    final isAr = settings.language == 'ar';
    final df = DateFormat('d MMMM yyyy', isAr ? 'ar' : 'fr_FR');

    return Scaffold(
      appBar: AppBar(
        title: Text(isAr ? 'الإعدادات' : 'Paramètres',
            style: const TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        children: [
          _sectionTitle(isAr ? '👤 المستخدم' : '👤 Utilisateur'),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppTheme.paleOrange,
                child: Icon(Icons.person, color: AppTheme.primaryOrange),
              ),
              title: Text(settings.userName,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(isAr ? 'اسم المستخدم' : "Nom d'utilisateur"),
              trailing: const Icon(Icons.edit, color: AppTheme.deepOrange),
              onTap: () async {
                final ctrl = TextEditingController(text: settings.userName);
                final v = await showDialog<String>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(isAr ? 'الاسم' : 'Nom'),
                    content: TextField(controller: ctrl, autofocus: true),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: Text(isAr ? 'إلغاء' : 'Annuler')),
                      ElevatedButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: Text(isAr ? 'حفظ' : 'Valider')),
                    ],
                  ),
                );
                if (v != null && v.trim().isNotEmpty) await settings.setUserName(v.trim());
              },
            ),
          ),

          const SizedBox(height: 8),
          _sectionTitle(isAr ? '⚙️ إعدادات الدورة' : '⚙️ Paramètres du cycle'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.calendar_today, color: AppTheme.primaryOrange),
                  title: Text(isAr ? 'تاريخ بداية الدورة' : 'Début du cycle'),
                  subtitle: Text(df.format(settings.cycleStart)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: settings.cycleStart,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2050),
                    );
                    if (picked != null) await settings.updateCycle(start: picked);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.work, color: AppTheme.workGreen),
                  title: Text(isAr ? 'أيام العمل' : 'Jours de travail'),
                  trailing: _numberBadge(settings.workDays),
                  onTap: () => _editNumber(context, settings,
                      isAr ? 'أيام العمل' : 'Jours de travail',
                      settings.workDays,
                      (v) => settings.updateCycle(work: v)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.beach_access, color: AppTheme.restRed),
                  title: Text(isAr ? 'أيام العطلة' : 'Jours de repos'),
                  trailing: _numberBadge(settings.restDays),
                  onTap: () => _editNumber(context, settings,
                      isAr ? 'أيام العطلة' : 'Jours de repos',
                      settings.restDays,
                      (v) => settings.updateCycle(rest: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.swap_horiz, color: AppTheme.deepOrange),
                  title: Text(isAr ? 'الدورة تبدأ بالعطلة' : 'Cycle commence par le repos'),
                  value: settings.startsWithRest,
                  activeColor: AppTheme.primaryOrange,
                  onChanged: (v) => settings.updateCycle(startsRest: v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),
          _sectionTitle(isAr ? '📋 أنظمة سريعة' : '📋 Systèmes rapides'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _preset(settings, '28/28', 28, 28),
              _preset(settings, '14/14', 14, 14),
              _preset(settings, '20/20', 20, 20),
              _preset(settings, '30/15', 30, 15),
              _preset(settings, '21/21', 21, 21),
              _preset(settings, '7/7', 7, 7),
            ],
          ),

          const SizedBox(height: 16),
          _sectionTitle(isAr ? '🌐 اللغة' : '🌐 Langue'),
          Card(
            child: Column(
              children: [
                RadioListTile<String>(
                  title: const Text('🇩🇿 العربية'),
                  value: 'ar', activeColor: AppTheme.primaryOrange,
                  groupValue: settings.language,
                  onChanged: (v) => settings.setLanguage(v!),
                ),
                RadioListTile<String>(
                  title: const Text('🇫🇷 Français'),
                  value: 'fr', activeColor: AppTheme.primaryOrange,
                  groupValue: settings.language,
                  onChanged: (v) => settings.setLanguage(v!),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),
          _sectionTitle(isAr ? '🔔 التنبيهات والمظهر' : '🔔 Alertes & apparence'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active, color: AppTheme.primaryOrange),
                  title: Text(isAr ? 'تنبيهات قبل تغيير الفترة' : 'Alertes de changement de phase'),
                  subtitle: Text(isAr ? 'قبل 3 أيام و يوم واحد' : "3 jours et 1 jour avant"),
                  value: settings.notificationsEnabled,
                  activeColor: AppTheme.primaryOrange,
                  onChanged: (v) => settings.setNotifications(v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode, color: AppTheme.deepOrange),
                  title: Text(isAr ? 'الوضع الليلي' : 'Mode sombre'),
                  value: settings.darkMode,
                  activeColor: AppTheme.primaryOrange,
                  onChanged: settings.setDarkMode,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ===== Card: PDF Export =====
          Card(
            color: AppTheme.paleOrange,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryOrange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isAr ? 'تصدير الرزنامة PDF' : 'Exporter le calendrier en PDF',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.deepOrange,
                                  fontSize: 15),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isAr ? '12 شهرًا كاملة + لوحة التحكم' : '12 mois complets + tableau de bord',
                              style: const TextStyle(color: AppTheme.grayText, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.share),
                      label: Text(isAr ? 'توليد ومشاركة PDF' : 'Générer & partager'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryOrange,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        await PdfExportService.generateAndShare(settings, context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.paleOrange,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.primaryOrange),
                  ),
                  child: const Text('SONATRACH • Work 28/28 Pro',
                      style: TextStyle(color: AppTheme.deepOrange, fontWeight: FontWeight.w900)),
                ),
                const SizedBox(height: 6),
                const Text('v1.0.0 • SOUDANI.AK...INST',
                    style: TextStyle(color: AppTheme.grayText, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const DeveloperFooter(),
        ],
      ),
    );
  }

  Widget _numberBadge(int n) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: AppTheme.primaryOrange, borderRadius: BorderRadius.circular(20)),
        child: Text('$n', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
      );

  Widget _preset(SettingsService s, String label, int w, int r) {
    final active = s.workDays == w && s.restDays == r;
    return ChoiceChip(
      label: Text(label,
          style: TextStyle(color: active ? Colors.white : AppTheme.deepOrange, fontWeight: FontWeight.w800)),
      selected: active,
      selectedColor: AppTheme.primaryOrange,
      backgroundColor: AppTheme.paleOrange,
      onSelected: (_) => s.updateCycle(work: w, rest: r),
    );
  }

  void _editNumber(BuildContext ctx, SettingsService s, String title, int initial, Function(int) onSet) async {
    final ctrl = TextEditingController(text: '$initial');
    final v = await showDialog<int>(
      context: ctx,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctrl, keyboardType: TextInputType.number, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(c, int.tryParse(ctrl.text) ?? initial), child: const Text('OK')),
        ],
      ),
    );
    if (v != null && v > 0 && v < 365) onSet(v);
  }

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Text(t, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppTheme.deepOrange)),
      );
}
