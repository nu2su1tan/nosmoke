import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show ScaffoldMessenger, SnackBar;

import '../../../app/links.dart';

import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/large_title_page.dart';
import '../data/purchase_service.dart';
import '../domain/entitlements.dart';
import 'plan_controller.dart';
import '../../../l10n/tr.dart';

/// Открывает экран подписки, если функция недоступна. Возвращает true,
/// когда доступ есть (сразу или после покупки).
Future<bool> requirePremium(
  BuildContext context,
  PlanController plan,
  PremiumFeature feature,
) async {
  if (plan.can(feature)) return true;
  await Navigator.of(context).push<void>(
    CupertinoPageRoute(
      fullscreenDialog: true,
      builder: (_) => PaywallScreen(plan: plan, feature: feature),
    ),
  );
  return plan.can(feature);
}

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key, required this.plan, this.feature});

  final PlanController plan;
  final PremiumFeature? feature;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  @override
  void initState() {
    super.initState();
    widget.plan.addListener(_onPlan);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.plan.loadProducts();
    });
  }

  void _onPlan() {
    if (widget.plan.isPremium && mounted) Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    widget.plan.removeListener(_onPlan);
    super.dispose();
  }

  /// Новое сообщение сразу заменяет прежнее, а не ждёт в очереди.
  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _buy(String id) async {
    switch (await widget.plan.buy(id)) {
      case PurchaseOutcome.purchased:
      case PurchaseOutcome.cancelled:
        break; // экран закроется сам; отмену не комментируем
      case PurchaseOutcome.pending:
        _say(tr.pwPending);
      case PurchaseOutcome.failed:
        _say(tr.pwBuyFailed);
    }
  }

  Future<void> _restore() async {
    final active = await widget.plan.restore();
    if (active == null) _say(tr.pwStoreDown);
    if (active == false) _say(tr.pwRestoreNone);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final plan = widget.plan;
    return ModalPage(
      title: 'NoSmoke+',
      child: ListenableBuilder(
        listenable: plan,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            Text(tr.pwTitle, style: t.title),
            const SizedBox(height: 12),
            Text(
              widget.feature == null
                  ? tr.pwFreeForever
                  : tr.pwFeatureIncluded(widget.feature!.title),
              style: t.callout,
            ),
            AppSection(
              padding: const EdgeInsets.only(top: 28),
              header: tr.pwIncluded,
              children: [
                for (final f in PremiumFeature.available)
                  AppRow(
                    title: f.title,
                    leading: Icon(
                      CupertinoIcons.checkmark_alt,
                      size: 20,
                      color: context.colors.ink,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            if (plan.loading)
              const Center(child: CupertinoActivityIndicator())
            else if (plan.products.isEmpty)
              Text(tr.pwStoreDown, style: t.callout)
            else
              for (final p in plan.products) ...[
                AppButton(
                  label: '${p.title} · ${p.price}',
                  onPressed: () => _buy(p.id),
                ),
                const SizedBox(height: 8),
              ],
            AppButton(
              label: tr.pwRestore,
              style: AppButtonStyle.text,
              onPressed: _restore,
            ),
            const SizedBox(height: 16),
            Text(tr.pwLegal, style: t.caption),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                AppButton(
                  label: tr.pwTerms,
                  style: AppButtonStyle.text,
                  onPressed: () => openExternalUrl(termsOfUseUrl),
                ),
                if (privacyPolicyUrl.isNotEmpty)
                  AppButton(
                    label: tr.pwPrivacyPolicy,
                    style: AppButtonStyle.text,
                    onPressed: () => openExternalUrl(privacyPolicyUrl),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
