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
import '../../../core/ui/haptics.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/number_parsing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/enum_labels.dart';
import '../../../l10n/tr.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/share_service.dart';
import '../../health/domain/health_milestones.dart';
import '../../helper/presentation/helper_screen.dart';
import '../../profile/domain/currencies.dart';
import '../../profile/presentation/currency_picker.dart';
import '../../profile/domain/profile.dart';
import 'welcome_hero.dart';

/// Шаги онбординга. Один вопрос — один экран: на маленьком телефоне ничего
/// не прячется под кнопкой, и каждый ответ получает внимание.
enum _Step { welcome, habit, price, why, triggers, mode, summary }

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
  static final _totalSteps = _Step.values.length;
  final _page = PageController();
  int _index = 0;
  _Step get _step => _Step.values[_index];

  // Ответы с разумными значениями по умолчанию.
  int _cigsPerDay = 15;
  final _priceCtrl = TextEditingController(text: '2000');
  bool _reminders = true;
  bool _priceTouched = false;
  bool _currencyInited = false;
  int _cigsPerPack = 20;
  int _years = 5;
  String _currency = ''; // символ из справочника или своя
  final Set<Trigger> _triggers = {};
  final Set<Motivation> _motivations = {};
  final _motivationCtrl = TextEditingController();
  QuitMode _mode = QuitMode.cold;
  DateTime _quitDate = dateOnly(DateTime.now());

  @override
  void dispose() {
    _page.dispose();
    _priceCtrl.dispose();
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
    _currency = cur;
    if (!_priceTouched) {
      _priceCtrl.text = defaultPackPrice(cur).round().toString();
    }
  }

  AppL10n get l => AppL10n.of(context);

  double get _price => parseDecimal(_priceCtrl.text) ?? 0;

  String get _currencyValue => _currency.trim();

  /// Цена и валюта обязательны: без них не посчитать экономию.
  bool get _canContinue => switch (_step) {
    _Step.price => _price > 0 && _currencyValue.isNotEmpty,
    _ => true,
  };

  /// На необязательных шагах без ответа кнопка честно говорит «Пропустить»,
  /// но выглядит второстепенной: интерфейс не подталкивает пропускать.
  bool get _skippable => switch (_step) {
    _Step.why => _motivations.isEmpty && _motivationCtrl.text.trim().isEmpty,
    _Step.triggers => _triggers.isEmpty,
    _ => false,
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
    if (_step == _Step.summary) {
      widget.analytics.log(Ev.onboardingDone, {'reminders': _reminders});
      widget.onDone(_buildProfile(), _reminders);
      return;
    }
    _page.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    FocusScope.of(context).unfocus();
    _page.previousPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  String get _buttonLabel => switch (_step) {
    _Step.welcome => l.onbStart,
    _Step.summary => l.onbReady,
    _ when _skippable => l.onbSkip,
    _ => l.onbNext,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final questions = _totalSteps - 1; // приветствие — не вопрос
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
                      child: _index > 0
                          ? CupertinoButton(
                              padding: EdgeInsets.zero,
                              onPressed: _back,
                              child: Icon(
                                CupertinoIcons.chevron_back,
                                color: c.ink,
                                semanticLabel: l.helperBack,
                              ),
                            )
                          : null,
                    ),
                    const Spacer(),
                    if (_index > 0)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Text(
                          '${two(_index)} / ${two(questions)}',
                          style: t.label,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Opacity(
                opacity: _index == 0 ? 0 : 1,
                child: AppProgressBar(value: _index / questions),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) {
                  widget.analytics.log(Ev.onboardingStep, {'step': i});
                  setState(() => _index = i);
                },
                children: [
                  for (final s in _Step.values)
                    switch (s) {
                      _Step.welcome => _welcome(),
                      _Step.habit => _habitStep(),
                      _Step.price => _priceStep(),
                      _Step.why => _whyStep(),
                      _Step.triggers => _triggersStep(),
                      _Step.mode => _modeStep(),
                      _Step.summary => _summaryStep(),
                    },
                ],
              ),
            ),
            // Неактивная кнопка без объяснения непонятна: говорим, чего не хватает.
            if (!_canContinue)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Text(
                  l.onbPriceNeeded,
                  key: const Key('continue-hint'),
                  textAlign: TextAlign.center,
                  style: t.caption,
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: AppButton(
                label: _buttonLabel,
                style: _skippable
                    ? AppButtonStyle.outlined
                    : AppButtonStyle.filled,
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
    final compact = _isCompact(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, compact ? 20 : 32, 20, 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: compact ? t.title.copyWith(fontSize: 28) : t.title,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 12),
            Text(subtitle, style: t.callout),
          ],
          SizedBox(height: compact ? 20 : 32),
          child,
        ],
      ),
    );
  }

  /// Невысокий экран (iPhone SE и крупный шрифт): ужимаем отступы и числа,
  /// чтобы ответы помещались над кнопкой без прокрутки.
  bool _isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).height < 700;

  Widget _welcome() {
    final t = context.type;
    final c = context.colors;
    final compact = _isCompact(context);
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
                // Иллюстрация занимает всё свободное место над текстом; на
                // невысоком экране свободного места нет, и она не рисуется.
                const Expanded(child: WelcomeHero()),
                if (!compact) ...[
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: c.positive,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'NOSMOKE',
                        style: t.label.copyWith(letterSpacing: 2, color: c.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
                Text(
                  l.onbWelcomeTitle,
                  style: t.display.copyWith(
                    fontSize: compact ? 32 : 42,
                    letterSpacing: compact ? -1.2 : -2,
                    height: 1.02,
                  ),
                ),
                SizedBox(height: compact ? 10 : 14),
                Text(l.onbWelcomeBody, style: t.callout),
                SizedBox(height: compact ? 14 : 20),
                // Что даст приложение — до того, как мы начнём спрашивать.
                for (final (icon, tint, text) in [
                  (
                    CupertinoIcons.exclamationmark_circle_fill,
                    c.accent,
                    l.onbProp1,
                  ),
                  (CupertinoIcons.chart_bar_alt_fill, c.positive, l.onbProp2),
                  (CupertinoIcons.lock_fill, c.ink, l.onbProp3),
                ])
                  Padding(
                    padding: EdgeInsets.only(bottom: compact ? 6 : 8),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.fill,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: compact ? 8 : 10,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: tint.withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(icon, size: 18, color: tint),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                text,
                                style: t.callout.copyWith(
                                  color: c.ink,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          l.helperLink,
                          style: t.callout.copyWith(
                            color: c.ink,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: c.inkTertiary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        CupertinoIcons.chevron_right,
                        size: 14,
                        color: c.ink,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Гигантское число с кнопками «−/+» и ползунком: ползунком — быстро,
  /// кнопками — точно.
  Widget _bigNumber({
    required String unit,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    final t = context.type;
    void set(int v) => setState(() => onChanged(v.clamp(min, max)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  // Гигантское число сжимается, если не помещается.
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$value',
                        style: _isCompact(context)
                            ? t.display.copyWith(
                                fontSize: 80,
                                letterSpacing: -3.5,
                              )
                            : t.display,
                      ),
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
            ),
            _StepButtons(
              onLess: value > min ? () => set(value - 1) : null,
              onMore: value < max ? () => set(value + 1) : null,
            ),
          ],
        ),
        SizedBox(height: _isCompact(context) ? 4 : 16),
        SizedBox(
          width: double.infinity,
          child: CupertinoSlider(
            value: value.toDouble().clamp(min.toDouble(), max.toDouble()),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            activeColor: context.colors.ink,
            onChanged: (v) => set(v.round()),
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
        SizedBox(height: _isCompact(context) ? 8 : 24),
        // Второй вопрос компактный, чтобы влезал на маленький экран.
        AppSection(
          padding: EdgeInsets.zero,
          children: [
            _StepperRow(
              key: const Key('onb-years'),
              title: l.onbYearsTitle,
              value: '$_years ${l.yearsUnit(_years)}',
              onLess: _years > 0 ? () => setState(() => _years--) : null,
              onMore: _years < 70 ? () => setState(() => _years++) : null,
            ),
          ],
        ),
      ],
    ),
  );

  Widget _priceStep() {
    final t = context.type;
    final ready = _price > 0 && _currencyValue.isNotEmpty;
    final monthly = ready ? _price / _cigsPerPack * _cigsPerDay * 30 : 0.0;
    return _stepPage(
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
            suffix: CurrencyButton(
              currency: _currency,
              onChanged: (cur) => setState(() => _selectCurrency(cur)),
            ),
          ),
          const SizedBox(height: 16),
          AppSection(
            padding: EdgeInsets.zero,
            children: [
              _StepperRow(
                key: const Key('onb-pack'),
                title: l.setCigsPerPack,
                value: '$_cigsPerPack',
                onLess: _cigsPerPack > 5
                    ? () => setState(() => _cigsPerPack--)
                    : null,
                onMore: _cigsPerPack < 50
                    ? () => setState(() => _cigsPerPack++)
                    : null,
              ),
            ],
          ),
          // Мгновенная отдача: ради этого числа мы и спрашиваем цену.
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: !ready
                ? const SizedBox(width: double.infinity)
                : Padding(
                    key: const Key('onb-cost-now'),
                    padding: const EdgeInsets.only(top: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.onbCostNow, style: t.label),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            l.onbPerMonth(formatMoney(monthly, _currency)),
                            // Спокойный цвет: красный в приложении — тревога.
                            style: t.numeral,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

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
        AppTextField(
          controller: _motivationCtrl,
          label: l.onbOwnWords,
          placeholder: l.onbOwnWordsHint,
          maxLines: 3,
          maxLength: 200,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 20),
        _chips(Motivation.values, _motivations, (m) => m.text(l)),
      ],
    ),
  );

  Widget _triggersStep() => _stepPage(
    title: l.onbTriggersTitle,
    subtitle: l.onbTriggersSubtitle,
    child: _chips(Trigger.values, _triggers, (t) => t.text(l)),
  );

  Widget _modeStep() {
    final today = dateOnly(DateTime.now());
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final custom = _quitDate != today && _quitDate != tomorrow;
    final schedule = buildGradualSchedule(_cigsPerDay);
    return _stepPage(
      title: l.onbModeTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSection(
            padding: EdgeInsets.zero,
            children: [
              _ChoiceRow(
                title: l.onbModeCold,
                subtitle: l.onbModeColdSub,
                selected: _mode == QuitMode.cold,
                onTap: () => setState(() => _mode = QuitMode.cold),
              ),
              _ChoiceRow(
                title: l.onbModeGradual,
                // План снижения виден сразу, а не только на итоговом экране.
                subtitle: _mode == QuitMode.gradual
                    ? l.onbSchedule(schedule.join(' → '))
                    : l.onbModeGradualSub,
                selected: _mode == QuitMode.gradual,
                onTap: () => setState(() => _mode = QuitMode.gradual),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(l.onbStartWhen, style: context.type.headline),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppChip(
                label: l.today,
                selected: _quitDate == today,
                onTap: () => setState(() => _quitDate = today),
              ),
              AppChip(
                label: l.tomorrow,
                selected: _quitDate == tomorrow,
                onTap: () => setState(() => _quitDate = tomorrow),
              ),
              AppChip(
                key: const Key('onb-date-other'),
                label: custom ? formatDayMonth(_quitDate) : l.onbOtherDate,
                selected: custom,
                onTap: _pickDate,
              ),
            ],
          ),
        ],
      ),
    );
  }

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
    final c = context.colors;
    final now = DateTime.now();
    // Кавычки только для своих слов, не для выбранных вариантов.
    final why = p.motivationText.isNotEmpty
        ? '«${p.motivationText}»'
        : p.motivations.map((m) => m.text(l)).join(', ');
    final firstWin = healthMilestones.first;
    return _stepPage(
      title: l.onbSummaryTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Главное — сколько вернётся: это и есть мотивация начать.
          Text(l.onbYearSaved, style: t.label),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              p.money(p.yearlySavings),
              key: const Key('onb-year-savings'),
              style: t.display.copyWith(fontSize: 64, letterSpacing: -2.5),
            ),
          ),
          const SizedBox(height: 8),
          Text(l.onbPerMonth(p.money(p.monthlySavings)), style: t.callout),
          AppSection(
            padding: const EdgeInsets.only(top: 24),
            children: [
              _SummaryRow(l.onbSumStart, formatHumanDate(p.quitDate, now)),
              _SummaryRow(
                l.onbSumMode,
                p.quitMode == QuitMode.cold ? l.onbModeCold : l.onbModeGradual,
              ),
              if (p.quitMode == QuitMode.gradual)
                _SummaryRow(
                  l.onbSumByWeek,
                  // Первая неделя уже со сниженным лимитом.
                  p.gradualSchedule.join(' → '),
                ),
              if (why.isNotEmpty) _SummaryRow(l.onbSumReason, why),
              if (p.quitMode == QuitMode.cold)
                _SummaryRow(
                  l.onbFirstWin(firstWin.title),
                  firstWin.description,
                  small: true,
                ),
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
                  activeTrackColor: c.positive,
                  onChanged: (v) {
                    Haptics.selection();
                    setState(() => _reminders = v);
                  },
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

/// Круглые кнопки «−» и «+» с зоной нажатия 44 pt.
class _StepButtons extends StatelessWidget {
  const _StepButtons({required this.onLess, required this.onMore});

  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RoundButton(
          icon: CupertinoIcons.minus,
          label: l.stepLess,
          onPressed: onLess,
        ),
        const SizedBox(width: 4),
        _RoundButton(
          icon: CupertinoIcons.plus,
          label: l.stepMore,
          onPressed: onMore,
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? 0.3 : 1,
        child: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(44, 44),
          onPressed: onPressed == null
              ? null
              : () {
                  Haptics.selection();
                  onPressed!();
                },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c.hairline, width: 1.2),
            ),
            child: Icon(icon, size: 18, color: c.ink),
          ),
        ),
      ),
    );
  }
}

/// Строка «вопрос — значение — −/+» для второстепенных чисел.
class _StepperRow extends StatelessWidget {
  const _StepperRow({
    super.key,
    required this.title,
    required this.value,
    required this.onLess,
    required this.onMore,
  });

  final String title;
  final String value;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.callout),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: t.headline.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          _StepButtons(onLess: onLess, onMore: onMore),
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
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: AppRow(
        title: title,
        subtitle: subtitle,
        onTap: () {
          if (!selected) Haptics.selection();
          onTap();
        },
        trailing: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? c.ink : Colors.transparent,
            border: Border.all(
              color: selected ? c.ink : c.hairline,
              width: 1.5,
            ),
          ),
          child: selected
              ? Icon(CupertinoIcons.check_mark, size: 13, color: c.bg)
              : null,
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.small = false});

  final String label;
  final String value;

  /// Длинный текст (описание вехи) — обычным размером, а не заголовком.
  final bool small;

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
          Text(value, style: small ? t.body : t.headline),
        ],
      ),
    );
  }
}
