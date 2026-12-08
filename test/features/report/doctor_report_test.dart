import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nosmoke/features/diary/domain/craving_entry.dart';
import 'package:nosmoke/features/profile/domain/profile.dart';
import 'package:nosmoke/features/relapse/domain/relapse.dart';
import 'package:nosmoke/features/report/domain/doctor_report.dart';
import 'package:nosmoke/features/report/presentation/doctor_pdf.dart';

import '../../helpers/fakes.dart';

final _now = DateTime(2026, 12, 8, 12);

Map<String, String> _rows(DoctorReport r) => {
  for (final s in r.sections)
    for (final (k, v) in s.rows) k: v,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('ru'));

  final p = makeProfile(cigs: 15, years: 8, quitDate: DateTime(2026, 10, 1));
  final relapses = [
    Relapse(at: DateTime(2026, 10, 20, 22), count: 3),
    Relapse(at: DateTime(2026, 11, 30, 21), count: 2),
  ];
  final diary = [
    for (var i = 0; i < 6; i++)
      CravingEntry(
        id: '$i',
        at: DateTime(2026, 12, 1 + i, 20),
        trigger: i.isEven ? Trigger.coffee : Trigger.alcohol,
        intensity: 4,
        overcame: i != 3,
      ),
    // Старше 30 дней: в отчёт не попадает.
    CravingEntry(id: 'old', at: DateTime(2026, 10, 5, 9), intensity: 1),
  ];

  test('facts for the doctor over the last 30 days', () {
    final rows = _rows(buildDoctorReport(p, relapses, diary, const [], _now));
    expect(rows['Стаж курения'], '8 лет');
    expect(rows['Сигарет в день'], '15');
    expect(rows['Всего срывов с начала'], '2');
    expect(rows['Срывов за последние 30 дней'], '1');
    expect(rows['Выкурено при срывах за 30 дней'], '2');
    expect(rows['Последний срыв'], contains('30 ноября 2026'));
    expect(rows['Записано эпизодов тяги'], '6');
    expect(rows['Пережито без сигареты'], '83%');
    expect(rows['Средняя сила (1–5)'], '4,0');
    expect(rows['Частые триггеры'], 'Кофе, Алкоголь');
  });

  test('empty logs show dashes, not zeros or errors', () {
    final rows = _rows(
      buildDoctorReport(p, const [], const [], const [], _now),
    );
    expect(rows['Последний срыв'], '—');
    expect(rows['Пережито без сигареты'], '—');
    expect(rows['Частые триггеры'], '—');
  });

  test('renders a PDF with an embedded Cyrillic font', () async {
    final pdf = await renderDoctorPdf(
      buildDoctorReport(p, relapses, diary, const [], _now),
    );
    expect(latin1.decode(pdf.sublist(0, 5)), '%PDF-');
    expect(latin1.decode(pdf, allowInvalid: true), contains('PTSans'));
    expect(pdf.length, greaterThan(10000));
  });
}
