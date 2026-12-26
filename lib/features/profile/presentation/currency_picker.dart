import 'package:flutter/cupertino.dart';

import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/haptics.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../l10n/tr.dart';
import '../domain/currencies.dart';

/// Своя валюта — до 5 символов, как в профиле.
const _customMaxLength = 5;

/// Экран выбора валюты: поиск, предложенные сверху, полный список с названиями
/// и кодами, ввод своей. Возвращает символ валюты или null при отмене.
Future<String?> showCurrencyPicker(
  BuildContext context, {
  required String current,
}) {
  return Navigator.of(context).push<String>(
    CupertinoPageRoute(
      fullscreenDialog: true,
      builder: (_) => CurrencyPickerScreen(current: current),
    ),
  );
}

class CurrencyPickerScreen extends StatefulWidget {
  const CurrencyPickerScreen({super.key, required this.current});

  final String current;

  @override
  State<CurrencyPickerScreen> createState() => _CurrencyPickerScreenState();
}

class _CurrencyPickerScreenState extends State<CurrencyPickerScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _pick(String symbol) {
    Haptics.selection();
    Navigator.of(context).pop(symbol);
  }

  /// Валюта страны и текущая — их чаще всего и ищут.
  List<String> get _suggested {
    final out = <String>[];
    final local = currencyForCountry(deviceCountryCode());
    if (local != null) out.add(local);
    if (widget.current.isNotEmpty && !out.contains(widget.current)) {
      out.add(widget.current);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final q = _query.trim();
    final suggested = q.isEmpty ? _suggested : const <String>[];
    // Предложенные не повторяем в общем списке.
    final found = currencies
        .where((c) => c.matches(q) && !suggested.contains(c.symbol))
        .toList();
    final exact = currencies.any(
      (c) =>
          c.code.toLowerCase() == q.toLowerCase() ||
          c.symbol.toLowerCase() == q.toLowerCase(),
    );
    final canUseCustom = q.isNotEmpty && !exact && q.length <= _customMaxLength;

    Widget row(String symbol) => _CurrencyRow(
      symbol: symbol,
      currency: currencyBySymbol(symbol),
      lang: lang,
      selected: symbol == widget.current,
      onTap: () => _pick(symbol),
    );

    return ModalPage(
      title: l.curTitle,
      closeLabel: l.cancel,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: CupertinoSearchTextField(
              key: const Key('currency-search'),
              controller: _search,
              placeholder: l.curSearch,
              placeholderStyle: TextStyle(
                fontSize: 15,
                color: context.colors.inkTertiary,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                if (suggested.isNotEmpty)
                  AppSection(
                    header: l.curSuggested,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    children: [for (final s in suggested) row(s)],
                  ),
                if (found.isNotEmpty)
                  AppSection(
                    header: q.isEmpty ? l.curAll : null,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    children: [for (final c in found) row(c.symbol)],
                  ),
                if (canUseCustom)
                  AppSection(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    footer: l.curCustomHint,
                    children: [
                      AppRow(
                        key: const Key('currency-custom'),
                        title: l.curUse(q),
                        leading: _SymbolBadge(q),
                        onTap: () => _pick(q),
                      ),
                    ],
                  ),
                if (q.isNotEmpty && found.isEmpty && !canUseCustom)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    child: Text(l.curNothing, style: context.type.callout),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencyRow extends StatelessWidget {
  const _CurrencyRow({
    required this.symbol,
    required this.currency,
    required this.lang,
    required this.selected,
    required this.onTap,
  });

  final String symbol;
  final Currency? currency;
  final String lang;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = currency;
    return AppRow(
      key: Key('currency-${c?.code ?? symbol}'),
      title: c?.name(lang) ?? context.l10n.curCustomName,
      subtitle: c?.code ?? symbol,
      leading: _SymbolBadge(symbol),
      trailing: selected
          ? Icon(
              CupertinoIcons.checkmark_alt,
              size: 22,
              color: context.colors.ink,
            )
          : null,
      onTap: onTap,
    );
  }
}

/// Круг с символом валюты — его глаз находит в списке быстрее всего.
class _SymbolBadge extends StatelessWidget {
  const _SymbolBadge(this.symbol);

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(color: c.fill, shape: BoxShape.circle),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(symbol, style: context.type.bodyStrong, maxLines: 1),
      ),
    );
  }
}

/// Кнопка валюты внутри поля цены: «₸ KZT ⌄». Без валюты — «Валюта ⌄».
class CurrencyButton extends StatelessWidget {
  const CurrencyButton({
    super.key,
    required this.currency,
    required this.onChanged,
  });

  final String currency;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final known = currencyBySymbol(currency);
    final empty = currency.isEmpty;
    final label = empty
        ? context.l10n.curChoose
        : known == null || known.symbol == known.code
        ? currency
        : '${known.symbol} ${known.code}';
    return Semantics(
      button: true,
      label: '${context.l10n.curTitle}: $label',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(right: 6),
        child: CupertinoButton(
          key: const Key('currency-button'),
          padding: EdgeInsets.zero,
          minimumSize: const Size(44, 44),
          onPressed: () async {
            FocusScope.of(context).unfocus();
            final picked = await showCurrencyPicker(context, current: currency);
            if (picked != null) onChanged(picked);
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: empty ? c.ink : c.bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: t.bodyStrong.copyWith(color: empty ? c.bg : c.ink),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    CupertinoIcons.chevron_down,
                    size: 14,
                    color: empty ? c.bg : c.inkSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
