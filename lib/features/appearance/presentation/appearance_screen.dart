import 'package:flutter/cupertino.dart';

import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../l10n/tr.dart';
import '../../plan/domain/entitlements.dart';
import '../../plan/presentation/paywall_screen.dart';
import '../../plan/presentation/plan_controller.dart';
import '../data/app_icon_service.dart';
import 'appearance_controller.dart';

Future<void> openAppearance(
  BuildContext context,
  AppearanceController appearance,
  PlanController plan,
) => Navigator.of(context).push<void>(
  CupertinoPageRoute(
    fullscreenDialog: true,
    builder: (_) => AppearanceScreen(appearance: appearance, plan: plan),
  ),
);

String paletteTitle(AppPalette p) => switch (p) {
  AppPalette.paper => tr.apPaper,
  AppPalette.stone => tr.apStone,
  AppPalette.sage => tr.apSage,
  AppPalette.sky => tr.apSky,
};

String _iconTitle(AppIconChoice i) => switch (i) {
  AppIconChoice.classic => tr.apIconClassic,
  AppIconChoice.graphite => tr.apIconGraphite,
  AppIconChoice.ocean => tr.apIconOcean,
  AppIconChoice.violet => tr.apIconViolet,
};

/// Тема и иконка. Основные («Бумага», красная иконка) бесплатны.
class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({
    super.key,
    required this.appearance,
    required this.plan,
  });

  final AppearanceController appearance;
  final PlanController plan;

  Future<bool> _premium(BuildContext context) =>
      requirePremium(context, plan, PremiumFeature.appearance);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return ModalPage(
      title: tr.apTitle,
      child: ListenableBuilder(
        listenable: appearance,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            AppSection(
              padding: const EdgeInsets.only(top: 12),
              header: tr.apTheme,
              children: [
                for (final p in AppPalette.values)
                  AppRow(
                    key: Key('palette-${p.name}'),
                    // Метка подписки — только если тема действительно закрыта.
                    title:
                        p == AppPalette.paper ||
                            plan.can(PremiumFeature.appearance)
                        ? paletteTitle(p)
                        : '${paletteTitle(p)} · NoSmoke+',
                    leading: _Swatch(
                      colors: p.colors(
                        dark ? Brightness.dark : Brightness.light,
                      ),
                    ),
                    trailing: appearance.palette == p
                        ? Icon(CupertinoIcons.checkmark_alt, color: c.positive)
                        : null,
                    onTap: () async {
                      if (p != AppPalette.paper && !await _premium(context)) {
                        return;
                      }
                      await appearance.setPalette(p);
                    },
                  ),
              ],
            ),
            if (appearance.icons.supported)
              AppSection(
                padding: const EdgeInsets.only(top: 28),
                header: tr.apIcon,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final i in AppIconChoice.values)
                          _IconTile(
                            icon: i,
                            selected: appearance.icon == i,
                            onTap: () async {
                              if (i != AppIconChoice.classic &&
                                  !await _premium(context)) {
                                return;
                              }
                              await appearance.setIcon(i);
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            Text(tr.apFooter, style: t.caption),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(
      // Оттенки тем мягкие: показываем подложку и линию, они заметнее фона.
      color: colors.fill,
      shape: BoxShape.circle,
      border: Border.all(color: colors.hairline, width: 3),
    ),
  );
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final AppIconChoice icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Semantics(
      button: true,
      selected: selected,
      label: _iconTitle(icon),
      child: GestureDetector(
        key: Key('icon-${icon.name}'),
        onTap: onTap,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? c.positive : const Color(0x00000000),
                  width: 2.5,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/icons/${icon.name}.png',
                  width: 64,
                  height: 64,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            const SizedBox(height: 6),
            ExcludeSemantics(child: Text(_iconTitle(icon), style: t.caption)),
          ],
        ),
      ),
    );
  }
}
