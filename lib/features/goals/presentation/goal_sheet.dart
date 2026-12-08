import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_overlays.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/utils/number_parsing.dart';
import '../../plan/domain/entitlements.dart';
import '../../plan/presentation/paywall_screen.dart';
import '../domain/savings_goal.dart';
import '../../../l10n/tr.dart';

/// Новая цель. Одна цель в очереди бесплатна, вторая и дальше — NoSmoke+.
Future<void> addGoal(BuildContext context, Session session) async {
  if (session.goals.active.isNotEmpty &&
      !await requirePremium(
        context,
        session.plan,
        PremiumFeature.savingsGoals,
      )) {
    return;
  }
  if (!context.mounted) return;
  await showGoalSheet(context, session);
}

/// Шит «Цель»: название и сумма. Для существующей цели — «Отметить покупку»,
/// «Копить сначала на это» и «Удалить».
Future<void> showGoalSheet(
  BuildContext context,
  Session session, {
  SavingsGoal? goal,
  bool reached = false,
}) async {
  final goals = session.goals;
  final isFirst = goal != null && goals.goal?.sameAs(goal) == true;
  final result = await showAppSheet<_GoalResult>(
    context,
    builder: (_) => _GoalSheet(
      initial: goal,
      currency: session.profile.currency,
      canBuy: reached,
      canMakeFirst: goal != null && !isFirst,
    ),
  );
  if (result == null) return;
  switch (result.action) {
    case _Action.save:
      goal == null
          ? await goals.add(result.goal!)
          : await goals.update(result.goal!);
    case _Action.delete:
      await goals.remove(goal!);
    case _Action.buy:
      await goals.markBought(goal!, DateTime.now());
    case _Action.first:
      await goals.makeFirst(goal!);
  }
}

enum _Action { save, delete, buy, first }

class _GoalResult {
  const _GoalResult(this.action, [this.goal]);

  final _Action action;
  final SavingsGoal? goal;
}

class _GoalSheet extends StatefulWidget {
  const _GoalSheet({
    this.initial,
    required this.currency,
    required this.canBuy,
    required this.canMakeFirst,
  });

  final SavingsGoal? initial;
  final String currency;
  final bool canBuy;
  final bool canMakeFirst;

  @override
  State<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends State<_GoalSheet> {
  late final _title = TextEditingController(text: widget.initial?.title ?? '');
  late final _amount = TextEditingController(
    text: widget.initial == null
        ? ''
        : widget.initial!.target.round().toString(),
  );

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  double? get _target => parseDecimal(_amount.text);

  bool get _valid => _title.text.trim().isNotEmpty && (_target ?? 0) > 0;

  @override
  Widget build(BuildContext context) {
    final initial = widget.initial;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetTitle(
            initial == null ? tr.goalNew : tr.goalHeader,
            subtitle: tr.goalSheetSub,
          ),
          const SizedBox(height: 12),
          AppTextField(
            fieldKey: const Key('goal-title'),
            controller: _title,
            label: tr.goalName,
            placeholder: tr.goalNameHint,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          AppTextField(
            fieldKey: const Key('goal-amount'),
            controller: _amount,
            label: widget.currency.isEmpty
                ? tr.goalAmount
                : tr.goalAmountCur(widget.currency),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 24),
          if (widget.canBuy) ...[
            AppButton(
              key: const Key('goal-buy'),
              label: tr.goalBuy,
              icon: CupertinoIcons.bag_fill,
              onPressed: () =>
                  Navigator.pop(context, const _GoalResult(_Action.buy)),
            ),
            const SizedBox(height: 10),
          ],
          AppButton(
            label: tr.save,
            style: widget.canBuy
                ? AppButtonStyle.outlined
                : AppButtonStyle.filled,
            onPressed: _valid
                ? () => Navigator.pop(
                    context,
                    _GoalResult(
                      _Action.save,
                      SavingsGoal(
                        title: _title.text.trim(),
                        target: _target!,
                        createdAt: initial?.createdAt ?? DateTime.now(),
                      ),
                    ),
                  )
                : null,
          ),
          if (widget.canMakeFirst)
            AppButton(
              key: const Key('goal-first'),
              label: tr.goalFirst,
              style: AppButtonStyle.text,
              onPressed: () =>
                  Navigator.pop(context, const _GoalResult(_Action.first)),
            ),
          if (initial != null)
            AppButton(
              label: tr.goalDelete,
              style: AppButtonStyle.text,
              onPressed: () =>
                  Navigator.pop(context, const _GoalResult(_Action.delete)),
            ),
        ],
      ),
    );
  }
}
