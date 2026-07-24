import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/event.dart';
import '../models/shift_cycle.dart';
import '../services/database_service.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';

/// Service to export a complete 28/28 Sonatrach calendar as a PDF.
/// The PDF includes:
///   - Page 1: Dashboard snapshot (current phase + counter + next phase)
///   - Pages 2..N: One full month per page (RTL Arabic calendar grid)
///   - Footer on every page:  "SOUDANI.AK...INST"  + brand  + page X/Y
class PdfExportService {
  static const String developer = 'SOUDANI.AK...INST';

  // Sonatrach palette → PDF color space
  static final PdfColor _orange      = PdfColor.fromHex('#F57C00');
  static final PdfColor _orangeDeep  = PdfColor.fromHex('#E65100');
  static final PdfColor _orangePale  = PdfColor.fromHex('#FFF3E0');
  static final PdfColor _green       = PdfColor.fromHex('#43A047');
  static final PdfColor _greenL      = PdfColor.fromHex('#C8E6C9');
  static final PdfColor _red         = PdfColor.fromHex('#E53935');
  static final PdfColor _redL        = PdfColor.fromHex('#FFCDD2');
  static final PdfColor _yellow      = PdfColor.fromHex('#FBC02D');
  static final PdfColor _yellowL     = PdfColor.fromHex('#FFF9C4');
  static final PdfColor _gray        = PdfColor.fromHex('#616161');
  static final PdfColor _dark        = PdfColor.fromHex('#212121');

  /// Standard Algerian holidays
  static List<UserEvent> _holidaysFor(int year) => AlgerianHolidays.forYear(year);

  /// Renders a calendar PDF for the 12 months starting at `cycleStart`.
  /// Returns the bytes (you can send to printer, share or save).
  static Future<Uint8List> buildCalendarPdf({
    required ShiftCycle cycle,
    required String language,
    required String userName,
  }) async {
    final pdf = pw.Document(
      title: 'Work 28/28 Pro - Sonatrach Calendar',
      author: developer,
      creator: 'Work 28/28 Pro',
      subject: 'Shift Calendar — Système 28/28',
    );

    // ---------- Page 1 : Dashboard ----------
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(0, 0, 0, 0),
        header: (ctx) => _headerBar(ctx, language),
        footer: (ctx) => _footerBar(ctx),
        build: (ctx) => [_dashboardPage(cycle, language, userName)],
      ),
    );

    // ---------- Pages 2..13 : 12 monthly calendars ----------
    final start = DateTime(cycle.cycleStart.year, cycle.cycleStart.month);
    for (int i = 0; i < 12; i++) {
      final monthDate = DateTime(start.year, start.month + i);
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(0, 0, 0, 0),
          header: (ctx) => _headerBar(ctx, language),
          footer: (ctx) => _footerBar(ctx),
          build: (ctx) => [_monthPage(monthDate.year, monthDate.month, cycle, language)],
        ),
      );
    }

    return pdf.save();
  }

  // ========== Page 1 ==========
  static pw.Widget _dashboardPage(
      ShiftCycle cycle, String lang, String user) {
    final today = DateTime.now();
    final info = cycle.statusFor(today);
    final remaining = cycle.remainingDays(today);
    final phaseStart = cycle.currentPhaseStart(today);
    final phaseEnd = cycle.currentPhaseEnd(today);
    final nextStart = cycle.nextPhaseStart(today);
    final nextInfo = cycle.statusFor(nextStart);
    final isWork = info.isWork;
    final main = isWork ? _green : _red;
    final mainL = isWork ? _greenL : _redL;

    final statusText =
        isWork ? '🟢 أنت في العمل' : '🔴 أنت في العطلة';
    final nextText = nextInfo.isWork ? 'العودة للعمل' : 'بداية العطلة';
    final df = DateFormat('d MMM yyyy',
        DateFormat('d MMMM yyyy', lang == 'ar' ? 'ar' : 'fr_FR').locale);
    final dfShort = DateFormat('dd/MM/yyyy', 'fr_FR');
    final dfDisplay = DateFormat('EEEE d MMMM', lang == 'ar' ? 'ar' : 'fr_FR');

    return pw.Padding(
      padding: const pw.EdgeInsets.fromLTRB(36, 110, 36, 36),
      child: pw.Directionality(
        textDirection: pw.TextDirection.rtl,
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            // Big title
            pw.Text('رزنامة العمل السنوية',
                style: pw.TextStyle(
                    fontSize: 24, fontWeight: pw.FontWeight.bold, color: _orangeDeep)),
            pw.SizedBox(height: 4),
            pw.Text(
              'Système 28/28 · بداية الدورة: ${DateFormat('dd/MM/yyyy').format(cycle.cycleStart)}',
              style: pw.TextStyle(fontSize: 11, color: _gray),
            ),
            pw.SizedBox(height: 18),

            // Greeting + status row
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                // Greeting (LTR)
                pw.Expanded(
                  child: pw.Container(
                    decoration: pw.BoxDecoration(
                      color: _orangePale,
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    padding: const pw.EdgeInsets.all(14),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('👤', style: const pw.TextStyle(fontSize: 28)),
                        pw.SizedBox(height: 6),
                        pw.Text('مرحبا,', style: pw.TextStyle(color: _gray, fontSize: 11)),
                        pw.Text(user,
                            style: pw.TextStyle(
                                fontSize: 14, fontWeight: pw.FontWeight.bold, color: _dark)),
                        pw.SizedBox(height: 6),
                        pw.Text(dfDisplay.format(today),
                            style: pw.TextStyle(color: _orangeDeep, fontSize: 11)),
                        pw.SizedBox(height: 8),
                        // developer line ALWAYS visible
                        pw.Row(
                          mainAxisSize: pw.MainAxisSize.min,
                          children: [
                            pw.Text('Développé par ',
                                style: pw.TextStyle(color: _gray, fontSize: 9)),
                            pw.Text(developer,
                                style: pw.TextStyle(
                                    color: _orangeDeep,
                                    fontSize: 9,
                                    fontWeight: pw.FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: 12),
                // Status card (RTL)
                pw.Expanded(
                  child: pw.Container(
                    decoration: pw.BoxDecoration(
                      color: mainL,
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    padding: const pw.EdgeInsets.all(14),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: pw.BoxDecoration(
                            color: main,
                            borderRadius: pw.BorderRadius.circular(20),
                          ),
                          child: pw.Text(statusText,
                              style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 12)),
                        ),
                        pw.SizedBox(height: 10),
                        pw.Text('الأيام المتبقية',
                            style: pw.TextStyle(color: _gray, fontSize: 10)),
                        pw.SizedBox(height: 4),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.end,
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Text('$remaining',
                                style: pw.TextStyle(
                                  color: main,
                                  fontSize: 48,
                                  fontWeight: pw.FontWeight.bold,
                                )),
                            pw.SizedBox(width: 6),
                            pw.Padding(
                              padding: const pw.EdgeInsets.only(bottom: 8),
                              child: pw.Text('يوم',
                                  style: pw.TextStyle(
                                      color: main,
                                      fontSize: 14,
                                      fontWeight: pw.FontWeight.bold)),
                            ),
                          ],
                        ),
                        // Progress
                        pw.Container(
                          height: 6,
                          decoration: pw.BoxDecoration(
                            borderRadius: pw.BorderRadius.circular(3),
                            color: main.shade(0.85),
                          ),
                          child: pw.Row(
                            children: [
                              pw.Expanded(
                                child: pw.Container(
                                  color: main,
                                ),
                              ),
                              pw.Expanded(
                                flex: (info.phaseLength - info.dayIndex).clamp(1, 100),
                                child: pw.SizedBox(),
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'اليوم ${info.dayIndex} من ${info.phaseLength}',
                          style:
                              pw.TextStyle(color: _gray, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            pw.SizedBox(height: 14),

            // Next phase + period card
            pw.Row(
              children: [
                pw.Expanded(
                  flex: 2,
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(12),
                    decoration: pw.BoxDecoration(
                      color: _orangePale,
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Row(
                      children: [
                        pw.Container(
                          width: 36, height: 36,
                          decoration: pw.BoxDecoration(
                            color: _orange,
                            shape: pw.BoxShape.circle,
                          ),
                          child: pw.Center(
                            child: pw.Text(
                              nextInfo.isWork ? '💼' : '🏖️',
                              style: const pw.TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                        pw.SizedBox(width: 10),
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.end,
                            children: [
                              pw.Text(nextText,
                                  style: pw.TextStyle(
                                      fontWeight: pw.FontWeight.bold,
                                      fontSize: 13)),
                              pw.Text(df.format(nextStart),
                                  style: pw.TextStyle(
                                      color: _orangeDeep,
                                      fontSize: 16,
                                      fontWeight: pw.FontWeight.bold)),
                            ],
                          ),
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: pw.BoxDecoration(
                            color: _orange,
                            borderRadius: pw.BorderRadius.circular(14),
                          ),
                          child: pw.Text(
                            'خلال $remaining يوم',
                            style: pw.TextStyle(
                                color: PdfColors.white,
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: 10),
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(12),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      borderRadius: pw.BorderRadius.circular(8),
                      border: pw.Border.all(color: _orange, width: 1.5),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('بداية الفترة',
                            style:
                                pw.TextStyle(color: _gray, fontSize: 9)),
                        pw.Text(dfShort.format(phaseStart),
                            style: pw.TextStyle(
                                color: _orangeDeep,
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 4),
                        pw.Text('نهاية الفترة',
                            style:
                                pw.TextStyle(color: _gray, fontSize: 9)),
                        pw.Text(dfShort.format(phaseEnd),
                            style: pw.TextStyle(
                                color: _orangeDeep,
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            pw.SizedBox(height: 14),

            // Stats row
            pw.Row(
              children: [
                _statBox('أيام العمل', '${cycle.workDays}', _green, _greenL),
                pw.SizedBox(width: 8),
                _statBox('أيام العطلة', '${cycle.restDays}', _red, _redL),
                pw.SizedBox(width: 8),
                _statBox('الدورة', '${cycle.cycleLength}', _orangeDeep, _orangePale),
              ],
            ),

            pw.SizedBox(height: 16),

            // Footer signature
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: _orangePale,
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('⚙️ ${cycle.workDays}/${cycle.restDays} - Sonatrach',
                      style: pw.TextStyle(
                          color: _orangeDeep,
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Text('Developed by $developer',
                      style: pw.TextStyle(
                          color: _orangeDeep,
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _statBox(String label, String value, PdfColor fg, PdfColor bg) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: pw.BoxDecoration(
            color: bg, borderRadius: pw.BorderRadius.circular(8)),
        child: pw.Column(
          children: [
            pw.Text(value,
                style: pw.TextStyle(
                  color: fg,
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                )),
            pw.Text(label,
                style: pw.TextStyle(color: _gray, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  // ========== Monthly page ==========
  static pw.Widget _monthPage(
      int year, int month, ShiftCycle cycle, String lang) {
    final locale = lang == 'ar' ? 'ar' : 'fr_FR';
    final monthName =
        DateFormat('MMMM', locale); // Arabic-aware month name
    final first = DateTime(year, month, 1);
    final startWeekday = (first.weekday + 1) % 7; // Sunday=0
    final daysInMonth = month == 2
        ? 28
        : (month == 4 || month == 6 || month == 9 || month == 11
            ? 30
            : 31);
    final holidayMap = {
      for (final e in _holidaysFor(year).where((e) => e.date.month == month))
        e.date.day: e,
    };

    final dayLabels = [
      'الأحد',
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
    ];

    final dtf = DateFormat('EEEE d MMMM', locale);

    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Padding(
        padding: const pw.EdgeInsets.fromLTRB(36, 90, 36, 36),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            // Month header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: pw.BoxDecoration(
                    color: _orange,
                    borderRadius: pw.BorderRadius.circular(20),
                  ),
                  child: pw.Text('$year',
                      style: pw.TextStyle(
                          color: PdfColors.white,
                          fontWeight: pw.FontWeight.bold)),
                ),
                pw.Text(
                  '${lang == "ar" ? "شهر" : "Mois"}: ${monthName.format(first)}',
                  style: pw.TextStyle(
                      color: _orangeDeep,
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold),
                ),
              ],
            ),
            pw.SizedBox(height: 14),

            // Calendar grid header
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(vertical: 6),
              decoration: pw.BoxDecoration(color: _orange),
              child: pw.Row(
                children: dayLabels
                    .map((l) => pw.Expanded(
                          child: pw.Center(
                            child: pw.Text(l,
                                style: pw.TextStyle(
                                    color: PdfColors.white,
                                    fontWeight: pw.FontWeight.bold,
                                    fontSize: 11)),
                          ),
                        ))
                    .toList(),
              ),
            ),

            // Calendar cells (6 rows)
            ...List.generate(6, (week) {
              final cells = <pw.Widget>[];
              for (int i = 0; i < 7; i++) {
                final dayIndex = week * 7 + i;
                final dateNum = dayIndex - startWeekday + 1;
                final inMonth = dateNum >= 1 && dateNum <= daysInMonth;
                final statusInfo =
                    inMonth ? cycle.statusFor(DateTime(year, month, dateNum)) : null;
                PdfColor bg;
                PdfColor fg;
                String? holidayName;
                if (inMonth && holidayMap.containsKey(dateNum)) {
                  bg = _yellowL;
                  fg = PdfColor.fromHex('#F57F17');
                  holidayName = lang == 'ar'
                      ? holidayMap[dateNum]!.titleAr
                      : holidayMap[dateNum]!.titleFr;
                } else if (inMonth && statusInfo!.isWork) {
                  bg = _greenL;
                  fg = _green;
                } else if (inMonth) {
                  bg = _redL;
                  fg = _red;
                } else {
                  bg = PdfColor.fromHex('#F5F5F5');
                  fg = PdfColor.fromHex('#BBBBBB');
                }
                cells.add(pw.Container(
                  height: 50,
                  margin: const pw.EdgeInsets.all(1),
                  decoration: pw.BoxDecoration(
                    color: bg,
                    border: pw.Border.all(
                        color: PdfColor.fromHex('#E0E0E0'), width: 0.5),
                  ),
                  alignment: pw.Alignment.topRight,
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          if (inMonth && statusInfo != null)
                            pw.Container(
                              width: 6, height: 6,
                              decoration: pw.BoxDecoration(
                                color: statusInfo.isWork ? _green : _red,
                                shape: pw.BoxShape.circle,
                              ),
                            ),
                          if (!(inMonth && statusInfo != null)) pw.SizedBox(),
                          pw.Text(inMonth ? '$dateNum' : '',
                              style: pw.TextStyle(
                                color: fg,
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 12,
                              )),
                        ],
                      ),
                      if (holidayName != null)
                        pw.Text(
                          holidayName,
                          style: pw.TextStyle(
                              color: fg,
                              fontSize: 7,
                              fontWeight: pw.FontWeight.bold),
                          maxLines: 1,
                          overflow: pw.TextOverflow.clip,
                        ),
                    ],
                  ),
                ));
              }
              return pw.Row(children: cells);
            }),

            pw.SizedBox(height: 14),

            // Legend
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                _legendChip(_green, _greenL, 'عمل'),
                pw.SizedBox(width: 12),
                _legendChip(_red, _redL, 'عطلة'),
                pw.SizedBox(width: 12),
                _legendChip(PdfColor.fromHex('#F57F17'), _yellowL, 'مناسبة'),
              ],
            ),

            pw.SizedBox(height: 16),

            // Holiday list
            if (holidayMap.isNotEmpty)
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: _orangePale,
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(color: _orange, width: 0.5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('🇩🇿 مناسبات الشهر',
                        style: pw.TextStyle(
                            color: _orangeDeep,
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 11)),
                    pw.SizedBox(height: 4),
                    ...holidayMap.entries.map((e) => pw.Text(
                          '${e.key.toString().padLeft(2, '0')}/$month/$year  —  ${lang == "ar" ? e.value.titleAr : e.value.titleFr}',
                          style: pw.TextStyle(color: _dark, fontSize: 9),
                        )),
                  ],
                ),
              ),

            pw.SizedBox(height: 14),

            // Developer footer line (page-body, in addition to page footer)
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 10),
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                border: pw.Border.all(color: _orange, width: 1),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Système ${cycle.workDays}/${cycle.restDays}',
                      style: pw.TextStyle(color: _orangeDeep, fontSize: 9)),
                  pw.Text('Développé par $developer',
                      style: pw.TextStyle(
                          color: _orangeDeep,
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _legendChip(PdfColor fg, PdfColor bg, String label) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: pw.BoxDecoration(
        color: bg,
        borderRadius: pw.BorderRadius.circular(14),
      ),
      child: pw.Text(label,
          style:
              pw.TextStyle(color: fg, fontWeight: pw.FontWeight.bold, fontSize: 10)),
    );
  }

  // ========== Header / Footer ==========
  static pw.Widget _headerBar(pw.Context ctx, String lang) {
    return pw.Container(
      height: 70,
      color: _orange,
      child: pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 30),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Container(
              width: 40, height: 40,
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                shape: pw.BoxShape.circle,
              ),
              alignment: pw.Alignment.center,
              child: pw.Text('28',
                  style: pw.TextStyle(
                      color: _orangeDeep,
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 14)),
            ),
            pw.SizedBox(width: 10),
            pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('SONATRACH',
                    style: pw.TextStyle(
                        color: PdfColors.white,
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 14)),
                pw.Text('Work 28/28 Pro',
                    style: pw.TextStyle(
                        color: PdfColors.white,
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 9)),
              ],
            ),
            pw.Spacer(),
            pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(developer,
                    style: pw.TextStyle(
                        color: _orangePale,
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 12)),
                pw.Text('Shift Calendar System',
                    style: pw.TextStyle(
                        color: _orangePale, fontSize: 8)),
              ],
            ),
            pw.SizedBox(width: 8),
            // accent rail
            pw.Container(
              width: 4,
              height: 40,
              color: _orangeDeep,
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _footerBar(pw.Context ctx) {
    return pw.Container(
      height: 24,
      decoration: pw.BoxDecoration(
        color: _orangePale,
        border: pw.Border(top: pw.BorderSide(color: _orange, width: 1)),
      ),
      padding: const pw.EdgeInsets.symmetric(horizontal: 30, vertical: 6),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(developer,
              style: pw.TextStyle(
                  color: _orangeDeep,
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 10)),
          pw.Text(
            'SONATRACH · Work 28/28 Pro · Page ${ctx.pageNumber} / ${ctx.pagesCount}',
            style: pw.TextStyle(color: _gray, fontSize: 8),
          ),
          pw.Text('© 2026 Sonatrach',
              style: pw.TextStyle(color: _gray, fontSize: 8)),
        ],
      ),
    );
  }

  // ========== Public helpers ==========
  /// Generate the PDF and immediately open the system print / share preview.
  static Future<void> generateAndShare(
      SettingsService settings, BuildContext context) async {
    final bytes = await buildCalendarPdf(
      cycle: settings.cycle,
      language: settings.language,
      userName: settings.userName,
    );
    final isAr = settings.language == 'ar';
    final filename =
        'Work2828_Sonatrach_${DateFormat('yyyy-MM-dd').format(DateTime.now())}'
        '.pdf';
    // Open preview (shares / print / save as PDF)
    await Printing.sharePdf(bytes: bytes, filename: filename);
    // Optional extra share to native share sheet
    // ignore: deprecated_member_use
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.primaryOrange,
          content: Text(
            isAr
                ? '✅ تم توليد $filename — جاهز للطباعة أو المشاركة'
                : '✅ $filename généré — prêt à imprimer ou partager',
            style: const TextStyle(color: Colors.white),
          ),
          action: SnackBarAction(
            label: isAr ? 'OK' : 'OK',
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
    }
  }
}

/// Convenience extension to use a shade of a PdfColor easily.
extension on PdfColor {
  PdfColor shade(double factor) {
    // Lightens towards white by `factor` (0..1).
    return PdfColor(
      r + ((1 - r) * factor).clamp(0.0, 1.0),
      g + ((1 - g) * factor).clamp(0.0, 1.0),
      b + ((1 - b) * factor).clamp(0.0, 1.0),
    );
  }
}
