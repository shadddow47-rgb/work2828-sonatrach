import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/shift_cycle.dart';
import '../services/pdf_service.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';
import '../widgets/developer_footer.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService>();
    final isAr = settings.language == 'ar';
    final cycle = settings.cycle;
    final today = DateTime.now();
    final info = cycle.statusFor(today);
    final phaseStart = cycle.currentPhaseStart(today);
    final phaseEnd = cycle.currentPhaseEnd(today);
    final remaining = cycle.remainingDays(today);
    final nextStart = cycle.nextPhaseStart(today);
    final nextInfo = cycle.statusFor(nextStart);

    final locale = isAr ? 'ar' : 'fr_FR';
    final df = DateFormat('d MMMM yyyy', locale);
    final dfShort = DateFormat('d MMM', locale);

    final isWork = info.isWork;
    final mainColor = isWork ? AppTheme.workGreen : AppTheme.restRed;
    final mainBg = isWork ? AppTheme.workGreenLight : AppTheme.restRedLight;
    final statusLabel = isWork
        ? (isAr ? '🟢 أنت في العمل' : '🟢 En service')
        : (isAr ? '🔴 أنت في العطلة' : '🔴 En repos');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Work 28/28 Pro',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.paleOrange,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.primaryOrange, width: 1),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_gas_station, color: AppTheme.primaryOrange, size: 16),
                  SizedBox(width: 4),
                  Text('SONATRACH',
                      style: TextStyle(
                          color: AppTheme.deepOrange,
                          fontWeight: FontWeight.w900,
                          fontSize: 11)),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryOrange,
        icon: const Icon(Icons.picture_as_pdf_rounded),
        label: Text(isAr ? 'تصدير PDF' : 'Export PDF'),
        onPressed: () async {
          await PdfExportService.generateAndShare(settings, context);
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Greeting card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: AppTheme.paleOrange,
                      child: const Icon(Icons.person,
                          color: AppTheme.primaryOrange, size: 30),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAr ? 'مرحبًا،' : 'Bienvenue,',
                            style: const TextStyle(
                                color: AppTheme.grayText, fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            settings.userName,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      df.format(today),
                      style: const TextStyle(
                          color: AppTheme.deepOrange,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Main status card
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [mainBg, Colors.white],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: mainColor.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
                border: Border.all(color: mainColor.withOpacity(0.3), width: 1.5),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: mainColor,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      statusLabel,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isAr ? 'الأيام المتبقية' : 'Jours restants',
                    style: const TextStyle(
                        color: AppTheme.grayText, fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$remaining',
                    style: TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.w900,
                      color: mainColor,
                      height: 1,
                    ),
                  ),
                  Text(
                    isAr ? 'يوم' : 'jours',
                    style: TextStyle(color: mainColor, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: info.dayIndex / info.phaseLength,
                      minHeight: 10,
                      backgroundColor: mainColor.withOpacity(0.15),
                      valueColor: AlwaysStoppedAnimation(mainColor),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isAr
                        ? 'اليوم ${info.dayIndex} من ${info.phaseLength}'
                        : 'Jour ${info.dayIndex} sur ${info.phaseLength}',
                    style: const TextStyle(
                        color: AppTheme.grayText, fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Period info
            Row(
              children: [
                Expanded(
                  child: _InfoTile(
                    icon: Icons.play_arrow_rounded,
                    color: AppTheme.workGreen,
                    label: isAr ? 'بداية الفترة' : 'Début période',
                    value: dfShort.format(phaseStart),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _InfoTile(
                    icon: Icons.stop_rounded,
                    color: AppTheme.restRed,
                    label: isAr ? 'نهاية الفترة' : 'Fin période',
                    value: dfShort.format(phaseEnd),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Next transition
            Card(
              color: AppTheme.paleOrange,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryOrange,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        nextInfo.isWork
                            ? Icons.work_rounded
                            : Icons.beach_access_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nextInfo.isWork
                                ? (isAr ? 'العودة للعمل' : 'Retour au travail')
                                : (isAr ? 'بداية العطلة' : 'Début du repos'),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            df.format(nextStart),
                            style: const TextStyle(
                                color: AppTheme.deepOrange,
                                fontWeight: FontWeight.w800,
                                fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryOrange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isAr ? 'خلال $remaining يوم' : 'Dans $remaining j',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Stats
            Row(
              children: [
                Expanded(
                  child: _StatBox(
                    icon: Icons.work_history_rounded,
                    color: AppTheme.workGreen,
                    label: isAr ? 'أيام العمل' : 'Jours travail',
                    value: '${cycle.workDays}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatBox(
                    icon: Icons.beach_access_rounded,
                    color: AppTheme.restRed,
                    label: isAr ? 'أيام العطلة' : 'Jours repos',
                    value: '${cycle.restDays}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatBox(
                    icon: Icons.autorenew_rounded,
                    color: AppTheme.primaryOrange,
                    label: isAr ? 'الدورة' : 'Cycle',
                    value: '${cycle.cycleLength}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                isAr
                    ? '⚙️ نظام ${cycle.workDays}/${cycle.restDays} - سوناطراك'
                    : '⚙️ Système ${cycle.workDays}/${cycle.restDays} - Sonatrach',
                style: const TextStyle(
                    color: AppTheme.grayText,
                    fontWeight: FontWeight.w600,
                    fontSize: 12),
              ),
            ),
            const SizedBox(height: 12),
            // Developer band inside page
            const DeveloperFooter(),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _InfoTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.grayText)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _StatBox({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 22,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.grayText),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
