import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_chip.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_overlays.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../l10n/tr.dart';
import '../../diary/domain/craving_entry.dart';
import '../../plan/domain/entitlements.dart';
import '../../plan/presentation/paywall_screen.dart';
import '../../profile/domain/profile.dart';
import '../domain/coping_plan.dart';
import 'plans_controller.dart';

/// Открывает планы «если — то» (NoSmoke+): без подписки сначала пейвол.
Future<void> openPlans(BuildContext context, Session session) async {
  if (!await requirePremium(
    context,
    session.plan,
    PremiumFeature.copingPlans,
  )) {
    return;
  }
  if (!context.mounted) return;
  await Navigator.of(context).push<void>(
    CupertinoPageRoute(
      fullscreenDialog: true,
      builder: (_) => PlansScreen(
        plans: session.plans,
        // Сначала триггеры, которые чаще встречаются в дневнике.
        topTrigger: session.diary.insights.topTrigger,
      ),
    ),
  );
}

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key, required this.plans, this.topTrigger});

  final PlansController plans;
  final Trigger? topTrigger;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final c = context.colors;
    final order = [
      ?topTrigger,
      for (final tr in Trigger.values)
        if (tr != topTrigger) tr,
    ];
    return ModalPage(
      title: tr.plTitle,
      child: ListenableBuilder(
        listenable: plans,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Text(tr.plIntro, style: t.callout),
            AppSection(
              padding: const EdgeInsets.only(top: 20),
              children: [
                for (final trig in order)
                  Builder(
                    builder: (context) {
                      final p = plans.forTrigger(trig);
                      return AppRow(
                        key: Key('plan-${trig.name}'),
                        title: trig.label,
                        subtitle: p == null ? tr.plNone : '→ ${p.actionLabel}',
                        trailing: Icon(
                          p == null
                              ? CupertinoIcons.plus_circle
                              : CupertinoIcons.pencil,
                          size: 20,
                          color: p == null ? c.inkTertiary : c.ink,
                        ),
                        onTap: () => _edit(context, trig, p),
                      );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, Trigger trig, CopingPlan? p) async {
    // null — закрыли без изменений, '' — удалить план.
    final action = await showAppSheet<String>(
      context,
      builder: (_) => _PlanSheet(trigger: trig, current: p?.action),
    );
    if (action != null) await plans.set(trig, action);
  }
}

class _PlanSheet extends StatefulWidget {
  const _PlanSheet({required this.trigger, this.current});

  final Trigger trigger;
  final String? current;

  @override
  State<_PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<_PlanSheet> {
  late String _chip = copingActions.contains(widget.current)
      ? widget.current!
      : '';
  late final _own = TextEditingController(
    text: copingActions.contains(widget.current) ? '' : widget.current ?? '',
  );

  String get _action => _own.text.trim().isNotEmpty ? _own.text.trim() : _chip;

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTitle(tr.plIf(widget.trigger.label.toLowerCase())),
          const SizedBox(height: 8),
          Text(tr.plThen, style: t.label),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in copingActions)
                AppChip(
                  label: copingLabel(a),
                  selected: _chip == a && _own.text.trim().isEmpty,
                  onTap: () => setState(() {
                    _chip = _chip == a ? '' : a;
                    _own.clear();
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _own,
            fieldKey: const Key('plan-own'),
            label: tr.plOwn,
            placeholder: tr.plOwnHint,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          AppButton(
            key: const Key('plan-save'),
            label: tr.save,
            onPressed: _action.isEmpty
                ? null
                : () => Navigator.pop(context, _action),
          ),
          if (widget.current != null) ...[
            const SizedBox(height: 10),
            AppButton(
              key: const Key('plan-delete'),
              label: tr.plDelete,
              style: AppButtonStyle.outlined,
              onPressed: () => Navigator.pop(context, ''),
            ),
          ],
        ],
      ),
    );
  }
}
