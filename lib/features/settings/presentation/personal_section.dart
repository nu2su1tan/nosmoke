import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_section.dart';
import '../../../l10n/tr.dart';
import '../../appearance/presentation/appearance_controller.dart';
import '../../appearance/presentation/appearance_screen.dart';
import '../../report/presentation/doctor_report_action.dart';
import '../../sos/presentation/sos_settings_screen.dart';

/// Настройки «под себя» (большей частью NoSmoke+): SOS, оформление, язык,
/// отчёт.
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
        if (appearance != null)
          AppRow(
            key: const Key('language-row'),
            title: tr.setLanguage,
            subtitle: languageTitle(appearance!.language),
            leading: const Icon(CupertinoIcons.globe, size: 22),
            trailing: chevron,
            onTap: () => pickLanguage(context, appearance!, session),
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

/// Название языка на нём самом, чтобы его узнал человек, который не понимает
/// текущий язык приложения.
String languageTitle(String? code) => switch (code) {
  'en' => 'English',
  'ru' => 'Русский',
  'kk' => 'Қазақша',
  _ => tr.setLanguageSystem,
};

Future<void> pickLanguage(
  BuildContext context,
  AppearanceController appearance,
  Session session,
) async {
  // Пустая строка — «как на устройстве»: null у pop означает отмену.
  final picked = await showCupertinoModalPopup<String>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: Text(tr.setLanguage),
      actions: [
        for (final code in [null, ...AppearanceController.languages])
          CupertinoActionSheetAction(
            key: Key('language-${code ?? 'system'}'),
            isDefaultAction: code == appearance.language,
            onPressed: () => Navigator.pop(ctx, code ?? ''),
            child: Text(languageTitle(code)),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.pop(ctx),
        child: Text(tr.cancel),
      ),
    ),
  );
  if (picked == null) return;
  await appearance.setLanguage(picked.isEmpty ? null : picked);
  // Новые строки появятся в `tr` на следующем кадре; после него пересоздаём
  // напоминания, иначе они придут на старом языке.
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => session.scheduler.refresh(),
  );
}
