import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../health_data/data/health_source.dart';
import '../../plan/presentation/plan_controller.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../l10n/tr.dart';
import '../../plan/domain/entitlements.dart';
import '../../plan/presentation/paywall_screen.dart';
import '../data/sos_prefs_controller.dart';
import '../domain/breathing.dart';

Future<void> openSosSettings(BuildContext context, Session session) =>
    Navigator.of(context).push<void>(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (_) => SosSettingsScreen(
          prefs: session.sosPrefs,
          plan: session.plan,
          health: session.services.health,
        ),
      ),
    );

/// Настройки SOS. «Спокойное» дыхание бесплатно; другие техники и свои
/// советы — NoSmoke+. Пейвол только здесь, а не в самом SOS.
class SosSettingsScreen extends StatefulWidget {
  const SosSettingsScreen({
    super.key,
    required this.prefs,
    required this.plan,
    required this.health,
  });

  final SosPrefsController prefs;
  final PlanController plan;
  final HealthSource health;

  @override
  State<SosSettingsScreen> createState() => _SosSettingsScreenState();
}

class _SosSettingsScreenState extends State<SosSettingsScreen> {
  final _tip = TextEditingController();

  SosPrefsController get _prefs => widget.prefs;

  @override
  void dispose() {
    _tip.dispose();
    super.dispose();
  }

  Future<bool> _premium() =>
      requirePremium(context, widget.plan, PremiumFeature.sosCustom);

  Future<void> _pick(BreathingTechnique t) async {
    if (!t.free && !await _premium()) return;
    await _prefs.setTechnique(t);
  }

  Future<void> _addTip() async {
    if (_tip.text.trim().isEmpty || !await _premium()) return;
    await _prefs.addTip(_tip.text);
    _tip.clear();
  }

  /// Бесплатно: это помощь, а не украшение.
  Future<void> _toggleHealth(bool v) async {
    if (v && !await widget.health.allowMindfulWrite()) {
      return;
    }
    await _prefs.setLogToHealth(v);
  }

  String _subtitle(BreathingTechnique t) => switch (t) {
    BreathingTechnique.calm => tr.brCalmSub,
    BreathingTechnique.box => tr.brBoxSub,
    BreathingTechnique.relax478 => tr.brRelaxSub,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return ModalPage(
      title: tr.sosSetTitle,
      child: ListenableBuilder(
        listenable: _prefs,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            AppSection(
              padding: const EdgeInsets.only(top: 12),
              header: tr.sosSetBreath,
              children: [
                for (final b in BreathingTechnique.values)
                  AppRow(
                    key: Key('breath-${b.name}'),
                    title: b.free || widget.plan.can(PremiumFeature.sosCustom)
                        ? b.title
                        : '${b.title} · NoSmoke+',
                    subtitle: _subtitle(b),
                    trailing: _prefs.technique == b
                        ? Icon(CupertinoIcons.checkmark_alt, color: c.positive)
                        : null,
                    onTap: () => _pick(b),
                  ),
              ],
            ),
            if (mindfulLoggingSupported)
              AppSection(
                padding: const EdgeInsets.only(top: 28),
                footer: tr.sosHealthFooter,
                children: [
                  AppRow(
                    title: tr.sosHealthRow,
                    trailing: CupertinoSwitch(
                      key: const Key('sos-health-switch'),
                      value: _prefs.logToHealth,
                      activeTrackColor: c.positive,
                      onChanged: _toggleHealth,
                    ),
                  ),
                ],
              ),
            AppSection(
              padding: const EdgeInsets.only(top: 28),
              header: tr.sosSetTips,
              footer: tr.sosSetTipsFooter,
              children: [
                for (var i = 0; i < _prefs.tips.length; i++)
                  AppRow(
                    key: Key('sos-tip-$i'),
                    title: _prefs.tips[i],
                    trailing: CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(44, 44),
                      onPressed: () => _prefs.removeTip(i),
                      child: Icon(
                        CupertinoIcons.minus_circle,
                        color: c.inkTertiary,
                        semanticLabel: tr.delete,
                      ),
                    ),
                  ),
                if (_prefs.tips.length < SosPrefsController.maxTips)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      children: [
                        AppTextField(
                          controller: _tip,
                          fieldKey: const Key('sos-tip-field'),
                          placeholder: tr.sosSetTipHint,
                          maxLength: 60,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 10),
                        AppButton(
                          key: const Key('sos-tip-add'),
                          label: tr.sosSetTipAdd,
                          icon: CupertinoIcons.plus,
                          style: AppButtonStyle.outlined,
                          onPressed: _tip.text.trim().isEmpty ? null : _addTip,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (!widget.plan.can(PremiumFeature.sosCustom))
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(tr.pwFreeForever, style: t.caption),
              ),
          ],
        ),
      ),
    );
  }
}
