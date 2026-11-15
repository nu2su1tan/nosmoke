import '../../progress/domain/progress.dart';
import '../../../l10n/tr.dart';

/// Когда приложение переключается из «борьбы» в «закрепление результата».
const maintenanceAfter = Duration(days: 90);

bool isMaintenance(ProgressSnapshot s) =>
    s.streakActive && s.smokeFree >= maintenanceAfter;

class MaintenanceTip {
  MaintenanceTip(this._title, this._body);

  final String Function() _title;
  final String Function() _body;

  String get title => _title();
  String get body => _body();
}

final maintenanceTips = <MaintenanceTip>[
  MaintenanceTip(() => tr.mt1t, () => tr.mt1b),
  MaintenanceTip(() => tr.mt2t, () => tr.mt2b),
  MaintenanceTip(() => tr.mt3t, () => tr.mt3b),
  MaintenanceTip(() => tr.mt4t, () => tr.mt4b),
];
