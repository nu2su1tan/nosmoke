import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_section.dart';
import '../../../l10n/tr.dart';
import '../../appearance/presentation/appearance_controller.dart';
import '../../appearance/presentation/appearance_screen.dart';
import '../../report/presentation/doctor_report_action.dart';
import '../../sos/presentation/sos_settings_screen.dart';

/// Настройки «под себя» (большей частью NoSmoke+): SOS, оформление, отчёт.
class PersonalSection extends StatelessWidget {
  const PersonalSection({super.key, required this.session, this.appearance});

  final Session session;
  final AppearanceController? appearance;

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
        if (appearance != null)
          AppRow(
            key: const Key('appearance-row'),
            title: tr.apRow,
            subtitle: paletteTitle(appearance!.palette),
            leading: const Icon(CupertinoIcons.paintbrush, size: 22),
            trailing: chevron,
            onTap: () => openAppearance(context, appearance!, session.plan),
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
