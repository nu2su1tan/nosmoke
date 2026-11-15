import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_chip.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_overlays.dart';
import '../../../core/ui/app_progress_bar.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/number_parsing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/tr.dart';
import '../../../l10n/enum_labels.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/share_service.dart';
import '../../helper/presentation/helper_screen.dart';
import '../../profile/domain/currencies.dart';
import '../../profile/domain/profile.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onDone,
    this.sharer = const SharePlusService(),
    this.analytics = const NoAnalytics(),
  });

  /// [reminders] — пользователь согласен на напоминания.
  final void Function(Profile profile, bool reminders) onDone;
  final ShareService sharer;
  final AnalyticsService analytics;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _totalSteps = 6;
  final _page = PageController();
  int _step = 0;

  // Ответы с разумными значениями по умолчанию.
  int _cigsPerDay = 15;
  final _priceCtrl = TextEditingController(text: '2000');
  bool _reminders = true;
  bool _priceTouched = false;
  bool _currencyInited = false;
  int _cigsPerPack = 20;
  int _years = 5;
  String? _currency; // выбранный чип
  final _customCurrencyCtrl = TextEditingController();
  bool _customCurrency = false;
  final Set<Trigger> _triggers = {};
  final Set<Motivation> _motivations = {};
  final _motivationCtrl = TextEditingController();
  QuitMode _mode = QuitMode.cold;
  DateTime _quitDate = dateOnly(DateTime.now());

  @override
  void dispose() {
    _page.dispose();
    _priceCtrl.dispose();
    _customCurrencyCtrl.dispose();
    _motivationCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_currencyInited) return;
    _currencyInited = true;
    // Валюту и цену пачки подставляем по стране устройства: меньше ввода.
    final cur = currencyForCountry(deviceCountryCode());
    if (cur != null) _selectCurrency(cur);
  }

  void _selectCurrency(String cur) {
    _customCurrency = false;
    _currency = cur;
    if (!_priceTouched) {
      _priceCtrl.text = defaultPackPrice(cur).round().toString();
    }
  }

  AppL10n get l => AppL10n.of(context);

  double get _price => parseDecimal(_priceCtrl.text) ?? 0;

  String get _currencyValue =>
      (_customCurrency ? _customCurrencyCtrl.text : _currency ?? '').trim();

  /// Цена и валюта обязательны: без них не посчитать экономию.
  bool get _canContinue => switch (_step) {
    2 => _price > 0 && _currencyValue.isNotEmpty,
    _ => true,
  };

  Profile _buildProfile() => Profile(
    cigsPerDay: _cigsPerDay,
    packPrice: _price,
    cigsPerPack: _cigsPerPack,
    yearsSmoking: _years,
    triggers: _triggers,
    motivations: _motivations,
    motivationText: _motivationCtrl.text.trim(),
    quitMode: _mode,
    quitDate: dateOnly(_quitDate),
    currency: _currencyValue,
  );

  void _next() {
    FocusScope.of(context).unfocus();
    if (_step == _totalSteps - 1) {
      widget.analytics.log(Ev.onboardingDone, {'reminders': _reminders});
      widget.onDone(_buildProfile(), _reminders);
      return;
    }
    _page.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() => _page.previousPage(
    duration: const Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
  );

  String get _buttonLabel {
    if (_step == 0) return l.onbStart;
    if (_step == _totalSteps - 1) return l.onbReady;
    final skippable =
        _step == 3 &&
        _triggers.isEmpty &&
        _motivations.isEmpty &&
        _motivationCtrl.text.isEmpty;
    return skippable ? l.onbSkip : l.onbNext;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 56,
                      child: _step > 0
                          ? CupertinoButton(
                              padding: EdgeInsets.zero,
                              onPressed: _back,
                              child: Icon(
                                CupertinoIcons.chevron_back,
                                color: c.ink,
                              ),
                            )
                          : null,
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Text(
                        '${two(_step + 1)} / ${two(_totalSteps)}',
                        style: t.label,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AppProgressBar(value: (_step + 1) / _totalSteps),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) {
                  widget.analytics.log(Ev.onboardingStep, {'step': i});
                  setState(() => _step = i);
                },
                children: [
                  _welcome(),
                  _habitStep(),
                  _priceStep(),
                  _whyStep(),
                  _modeStep(),
                  _summaryStep(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: AppButton(
                label: _buttonLabel,
                onPressed: _canContinue ? _next : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Шаги ----------

  Widget _stepPage({
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    final t = context.type;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.title),
          if (subtitle != null) ...[
            const SizedBox(height: 12),
            Text(subtitle, style: t.callout),
          ],
          const SizedBox(height: 32),
          child,
        ],
      ),
    );
  }

  Widget _welcome() {
    final t = context.type;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: ConstrainedBox(
          // Текст прижат к низу, а если не помещается, экран прокручивается.
          constraints: BoxConstraints(minHeight: box.maxHeight - 24),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('NOSMOKE', style: t.label),
                const SizedBox(height: 16),
                Text(
                  l.onbWelcomeTitle,
                  style: t.display.copyWith(
                    fontSize: 52,
                    letterSpacing: -2.4,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 20),
                Text(l.onbWelcomeBody, style: t.callout),
                const SizedBox(height: 8),
                // Не AppButton: на экране должна быть одна главная кнопка.
                CupertinoButton(
                  key: const Key('helper-link'),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  onPressed: () {
                    widget.analytics.log(Ev.helperOpened);
                    Navigator.of(context).push(
                      CupertinoPageRoute<void>(
                        builder: (_) => HelperScreen(
                          sharer: widget.sharer,
                          analytics: widget.analytics,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    l.helperLink,
                    style: t.callout.copyWith(color: context.colors.ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Гигантское число с подписью и ползунком.
  Widget _bigNumber({
    required String unit,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    final t = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            // Гигантское число сжимается, если не помещается (крупный шрифт).
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text('$value', style: t.display),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                unit,
                style: t.headline.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: CupertinoSlider(
            value: value.toDouble().clamp(min.toDouble(), max.toDouble()),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            activeColor: context.colors.ink,
            onChanged: (v) => setState(() => onChanged(v.round())),
          ),
        ),
      ],
    );
  }

  Widget _habitStep() => _stepPage(
    title: l.onbCigsTitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _bigNumber(
          unit: l.onbPerDay,
          value: _cigsPerDay,
          min: 1,
          max: 60,
          onChanged: (v) => _cigsPerDay = v,
        ),
        const SizedBox(height: 32),
        Text(l.onbYearsTitle, style: context.type.headline),
        const SizedBox(height: 16),
        _bigNumber(
          unit: l.onbYears,
          value: _years,
          min: 0,
          max: 50,
          onChanged: (v) => _years = v,
        ),
      ],
    ),
  );

  Widget _priceStep() => _stepPage(
    title: l.onbPriceTitle,
    subtitle: l.onbPriceSubtitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          fieldKey: const Key('price-field'),
          controller: _priceCtrl,
          label: l.onbPackPrice,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() => _priceTouched = true),
        ),
        const SizedBox(height: 24),
        Text(l.onbCurrencyLabel, style: context.type.label),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final cur in currencyOptions)
              AppChip(
                label: cur,
                selected: !_customCurrency && _currency == cur,
                onTap: () => setState(() => _selectCurrency(cur)),
              ),
            AppChip(
              label: l.onbOtherCurrency,
              selected: _customCurrency,
              onTap: () => setState(() => _customCurrency = true),
            ),
          ],
        ),
        if (_customCurrency) ...[
          const SizedBox(height: 16),
          AppTextField(
            fieldKey: const Key('custom-currency'),
            controller: _customCurrencyCtrl,
            label: l.onbCustomCurrency,
            placeholder: l.onbCustomCurrencyHint,
            maxLength: 5,
            onChanged: (_) => setState(() {}),
          ),
        ],
        const SizedBox(height: 32),
        _bigNumber(
          unit: l.onbCigsPerPack,
          value: _cigsPerPack,
          min: 10,
          max: 30,
          onChanged: (v) => _cigsPerPack = v,
        ),
      ],
    ),
  );

  Widget _chips<T>(List<T> values, Set<T> selected, String Function(T) label) =>
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final v in values)
            AppChip(
              label: label(v),
              selected: selected.contains(v),
              onTap: () => setState(
                () =>
                    selected.contains(v) ? selected.remove(v) : selected.add(v),
              ),
            ),
        ],
      );

  Widget _whyStep() => _stepPage(
    title: l.onbMotivationTitle,
    subtitle: l.onbMotivationSubtitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _chips(Motivation.values, _motivations, (m) => m.text(l)),
        const SizedBox(height: 16),
        AppTextField(
          controller: _motivationCtrl,
          label: l.onbOwnWords,
          placeholder: l.onbOptional,
          maxLines: 2,
          maxLength: 200,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        Text(l.onbTriggersTitle, style: context.type.headline),
        const SizedBox(height: 6),
        Text(l.onbTriggersSubtitle, style: context.type.callout),
        const SizedBox(height: 14),
        _chips(Trigger.values, _triggers, (t) => t.text(l)),
      ],
    ),
  );

  Widget _modeStep() => _stepPage(
    title: l.onbModeTitle,
    child: Column(
      children: [
        _ChoiceRow(
          title: l.onbModeCold,
          subtitle: l.onbModeColdSub,
          selected: _mode == QuitMode.cold,
          onTap: () => setState(() => _mode = QuitMode.cold),
        ),
        const Hairline(),
        _ChoiceRow(
          title: l.onbModeGradual,
          subtitle: l.onbModeGradualSub,
          selected: _mode == QuitMode.gradual,
          onTap: () => setState(() => _mode = QuitMode.gradual),
        ),
        const Hairline(),
        AppRow(
          title: l.onbStartDate,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  formatDate(_quitDate),
                  style: context.type.body.copyWith(
                    color: context.colors.inkSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                CupertinoIcons.chevron_right,
                size: 14,
                color: context.colors.inkTertiary,
              ),
            ],
          ),
          onTap: _pickDate,
        ),
      ],
    ),
  );

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    // Если приложение открыто с прошлых суток, дата могла устареть.
    var picked = _quitDate.isBefore(today) ? today : _quitDate;
    final result = await showAppSheet<DateTime>(
      context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          children: [
            SheetTitle(l.onbStartDate),
            SizedBox(
              height: 200,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: picked,
                minimumDate: today,
                maximumDate: today.add(const Duration(days: 365)),
                onDateTimeChanged: (d) => picked = d,
              ),
            ),
            const SizedBox(height: 8),
            AppButton(
              label: l.onbDone,
              onPressed: () => Navigator.pop(ctx, picked),
            ),
          ],
        ),
      ),
    );
    if (result != null) setState(() => _quitDate = dateOnly(result));
  }

  Widget _summaryStep() {
    final p = _buildProfile();
    final t = context.type;
    final why = p.motivationText.isNotEmpty
        ? p.motivationText
        : p.motivations.map((m) => m.text(l)).join(', ');
    return _stepPage(
      title: l.onbSummaryTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSection(
            padding: EdgeInsets.zero,
            children: [
              _SummaryRow(l.onbSumStart, formatDate(p.quitDate)),
              _SummaryRow(
                l.onbSumMode,
                p.quitMode == QuitMode.cold ? l.onbModeCold : l.onbModeGradual,
              ),
              if (p.quitMode == QuitMode.gradual)
                _SummaryRow(l.onbSumByWeek, p.gradualSchedule.join(' → ')),
              _SummaryRow(l.onbSumMonth, p.money(p.monthlySavings)),
              _SummaryRow(l.onbSumYear, p.money(p.yearlySavings)),
              if (why.isNotEmpty) _SummaryRow(l.onbSumReason, why),
            ],
          ),
          AppSection(
            padding: const EdgeInsets.only(top: 24),
            children: [
              AppRow(
                title: l.onbRemindersTitle,
                subtitle: l.onbRemindersBody,
                trailing: CupertinoSwitch(
                  key: const Key('onb-reminders'),
                  value: _reminders,
                  activeTrackColor: context.colors.positive,
                  onChanged: (v) => setState(() => _reminders = v),
                ),
              ),
            ],
          ),
          if (p.suggestDoctor)
            AppSection(
              padding: const EdgeInsets.only(top: 24),
              header: l.onbAdvice,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(l.onbDoctor, style: t.callout),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppRow(
      title: title,
      subtitle: subtitle,
      onTap: onTap,
      trailing: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? c.ink : Colors.transparent,
          border: Border.all(color: selected ? c.ink : c.hairline, width: 1.5),
        ),
        child: selected
            ? Icon(CupertinoIcons.check_mark, size: 13, color: c.bg)
            : null,
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.label),
          const SizedBox(height: 6),
          Text(value, style: t.headline),
        ],
      ),
    );
  }
}
