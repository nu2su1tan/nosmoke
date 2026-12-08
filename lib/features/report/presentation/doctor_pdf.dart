import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/utils/formatters.dart';
import '../../../l10n/tr.dart';
import '../domain/doctor_report.dart';

/// Шрифт с кириллицей и казахскими буквами (PT Sans, OFL).
Future<pw.ThemeData> _theme() async {
  final regular = await rootBundle.load('assets/fonts/PT_Sans-Web-Regular.ttf');
  final bold = await rootBundle.load('assets/fonts/PT_Sans-Web-Bold.ttf');
  return pw.ThemeData.withFont(
    base: pw.Font.ttf(regular),
    bold: pw.Font.ttf(bold),
  );
}

/// PDF на одной-двух страницах A4: заголовок, разделы таблицами, оговорка.
Future<Uint8List> renderDoctorPdf(DoctorReport r) async {
  const ink = PdfColor.fromInt(0xFF1C1B1A);
  const muted = PdfColor.fromInt(0xFF6B655E);
  const line = PdfColor.fromInt(0xFFE6E0D7);
  final doc = pw.Document(title: tr.drTitle, author: 'NoSmoke');
  doc.addPage(
    pw.MultiPage(
      theme: await _theme(),
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(48, 48, 48, 40),
      footer: (ctx) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Text(
              tr.drNote,
              style: const pw.TextStyle(fontSize: 8, color: muted),
            ),
          ),
          pw.SizedBox(width: 16),
          pw.Text(
            '${ctx.pageNumber}/${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: muted),
          ),
        ],
      ),
      build: (_) => [
        pw.Text(
          'NOSMOKE',
          style: pw.TextStyle(
            fontSize: 9,
            letterSpacing: 2,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Text(
          tr.drTitle,
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
            color: ink,
          ),
        ),
        pw.Text(
          tr.drSubtitle,
          style: const pw.TextStyle(fontSize: 13, color: muted),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          tr.drCreated(formatFullDate(r.createdAt)),
          style: const pw.TextStyle(fontSize: 10, color: muted),
        ),
        for (final s in r.sections) ...[
          pw.SizedBox(height: 22),
          pw.Text(
            s.title,
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          for (final (label, value) in s.rows)
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(vertical: 6),
              decoration: const pw.BoxDecoration(
                border: pw.Border(bottom: pw.BorderSide(color: line)),
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    flex: 3,
                    child: pw.Text(
                      label,
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                  ),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text(
                      value,
                      textAlign: pw.TextAlign.right,
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    ),
  );
  return doc.save();
}
