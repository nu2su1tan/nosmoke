import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_section.dart';
import '../../../l10n/tr.dart';
import '../../report/presentation/doctor_report_action.dart';
import '../../sos/presentation/sos_settings_screen.dart';

/// Настройки «под себя» (большей частью NoSmoke+): SOS, оформление, отчёт.
class PersonalSection extends StatelessWidget {
  const PersonalSection({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final chevron = Icon(
      CupertinoIcons.chevron_right,
      size: 16,
      color: context.colors.inkTertiary,
    );
    return AppSection(
      header: tr.setPersonal,
      children: [
        AppRow(
          key: const Key('sos-settings-row'),
          title: tr.sosSetRow,
          subtitle: session.sosPrefs.technique.title,
          leading: const Icon(CupertinoIcons.wind, size: 22),
          trailing: chevron,
          onTap: () => openSosSettings(context, session),
        ),
        AppRow(
          key: const Key('doctor-report-row'),
          title: tr.drRow,
          subtitle: tr.drRowSub,
          leading: const Icon(CupertinoIcons.doc_text, size: 22),
          trailing: chevron,
          onTap: () => shareDoctorReport(context, session),
        ),
      ],
    );
  }
}
