import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/links.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/share_service.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/number_parsing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/tr.dart';
import '../../profile/domain/currencies.dart';
import '../../profile/presentation/currency_picker.dart';
import '../../progress/presentation/share_card.dart';
import '../domain/helper_calc.dart';
import 'helper_share_card.dart';

/// Режим «Помогаю близкому»: без аккаунта и сервера. Считает, сколько человек
/// тратит на сигареты, подсказывает, как говорить без давления, и даёт
/// готовое сообщение, которым можно поделиться.
class HelperScreen extends StatefulWidget {
  const HelperScreen({
    super.key,
    required this.sharer,
    this.analytics = const NoAnalytics(),
  });

  final ShareService sharer;
  final AnalyticsService analytics;

  @override
  State<HelperScreen> createState() => _HelperScreenState();
}

class _HelperScreenState extends State<HelperScreen> {
  int _cigs = 15;
  final _priceCtrl = TextEditingController(text: '2000');
  bool _priceTouched = false;
  bool _inited = false;
  String _currency = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inited) return;
    _inited = true;
    final cur = currencyForCountry(deviceCountryCode());
    if (cur != null) _pick(cur);
  }

  void _pick(String cur) {
    _currency = cur;
    if (!_priceTouched) {
      _priceCtrl.text = defaultPackPrice(cur).round().toString();
    }
  }

  @override
  void dispose() {
    _priceCtrl.dispose();
    super.dispose();
  }

  HelperCalc get _calc => HelperCalc(
    cigsPerDay: _cigs,
    packPrice: parseDecimal(_priceCtrl.text) ?? 0,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final t = context.type;
    final calc = _calc;
    String money(double v) => formatMoney(v, _currency);
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                onPressed: () => Navigator.of(context).pop(),
                child: Icon(CupertinoIcons.chevron_back, color: c.ink),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.helperTitle, style: t.title),
                    const SizedBox(height: 12),
                    Text(l.helperIntro, style: t.callout),
                    AppSection(
                      header: l.helperCalcHeader,
                      padding: const EdgeInsets.only(top: 28),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('$_cigs · ${l.helperCigsPerDay}'),
                              CupertinoSlider(
                                value: _cigs.toDouble(),
                                min: 1,
                                max: 60,
                                divisions: 59,
                                activeColor: c.ink,
                                onChanged: (v) =>
                                    setState(() => _cigs = v.round()),
                              ),
                              const SizedBox(height: 8),
                              AppTextField(
                                fieldKey: const Key('helper-price'),
                                controller: _priceCtrl,
                                label: l.helperPackPrice,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                onChanged: (_) =>
                                    setState(() => _priceTouched = true),
                                suffix: CurrencyButton(
                                  currency: _currency,
                                  onChanged: (cur) =>
                                      setState(() => _pick(cur)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _Figure(l.helperPerMonth, money(calc.perMonth)),
                        _Figure(l.helperPerYear, money(calc.perYear)),
                        _Figure(l.helperPerTenYears, money(calc.perTenYears)),
                      ],
                    ),
                    AppSection(
                      header: l.helperDoHeader,
                      children: [
                        for (final s in [
                          l.helperDo1,
                          l.helperDo2,
                          l.helperDo3,
                          l.helperDo4,
                        ])
                          _Tip(s),
                      ],
                    ),
                    AppSection(
                      header: l.helperDontHeader,
                      children: [
                        for (final s in [
                          l.helperDont1,
                          l.helperDont2,
                          l.helperDont3,
                        ])
                          _Tip(s),
                      ],
                    ),
                    const SizedBox(height: 28),
                    AppButton(
                      key: const Key('helper-share'),
                      label: l.helperShare,
                      icon: CupertinoIcons.share,
                      onPressed: () => showImageShareSheet(
                        context,
                        title: l.helperCardTitle,
                        card: HelperShareCard(
                          perYear: money(calc.perYear),
                          perTenYears: money(calc.perTenYears),
                        ),
                        sharer: widget.sharer,
                        caption: l.helperShareText(
                          money(calc.perYear),
                          money(calc.perTenYears),
                          appDownloadUrl,
                        ),
                        onShare: () => widget.analytics.log(Ev.helperShared),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: t.callout)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(value, style: t.headline, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Text(text, style: context.type.body),
  );
}
