import Foundation

/// Общее для приложения и расширения виджетов.
enum NoSmokeShared {
  /// App Group: через него Flutter (home_widget) передаёт данные виджету,
  /// а Siri и Пункт управления — просьбу открыть SOS.
  static let appGroup = "group.kz.nosmoke.app"

  /// Флаг «открыть SOS» для запуска из Siri, «Команд» и Пункта управления.
  static let pendingSosKey = "pending_sos"

  static var defaults: UserDefaults? { UserDefaults(suiteName: appGroup) }
}
