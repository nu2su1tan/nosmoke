import '../../../l10n/tr.dart';

class SupportTip {
  SupportTip(this._title, this._body);

  final String Function() _title;
  final String Function() _body;

  String get title => _title();
  String get body => _body();
}

/// Проверенные практики, которые помогают не сорваться.
final supportTips = <SupportTip>[
  SupportTip(() => tr.tip1t, () => tr.tip1b),
  SupportTip(() => tr.tip2t, () => tr.tip2b),
  SupportTip(() => tr.tip3t, () => tr.tip3b),
  SupportTip(() => tr.tip4t, () => tr.tip4b),
  SupportTip(() => tr.tip5t, () => tr.tip5b),
  SupportTip(() => tr.tip6t, () => tr.tip6b),
];
