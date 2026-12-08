import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../plan/domain/entitlements.dart';
import '../../plan/presentation/paywall_screen.dart';
import '../../../l10n/tr.dart';
import '../domain/doctor_report.dart';
import 'doctor_pdf.dart';

/// Собирает PDF-отчёт и открывает «Поделиться» (почта, мессенджер, «Файлы»).
Future<void> shareDoctorReport(
  BuildContext context,
  Session s, {
  DateTime? now,
}) async {
  if (!await requirePremium(context, s.plan, PremiumFeature.doctorReport)) {
    return;
  }
  final at = now ?? DateTime.now();
  final report = buildDoctorReport(
    s.profile,
    s.relapses.items,
    s.diary.entries,
    s.smoked.items,
    at,
  );
  final pdf = await renderDoctorPdf(report);
  final date =
      '${at.year}-${at.month.toString().padLeft(2, '0')}-'
      '${at.day.toString().padLeft(2, '0')}';
  await s.services.sharer.shareFile(
    pdf,
    name: 'nosmoke-report-$date.pdf',
    mimeType: 'application/pdf',
    text: tr.drShareText,
  );
}
