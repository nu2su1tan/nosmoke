import AppIntents
import Foundation

/// «Хочу курить»: открывает приложение сразу на SOS. Работает из Siri,
/// «Команд», кнопки «Действие» и Пункта управления (iOS 18).
@available(iOS 16.0, *)
struct OpenSosIntent: AppIntent {
  static var title: LocalizedStringResource = "Open SOS"
  static var description = IntentDescription("Breathing and a 5-minute timer for a craving.")
  static var openAppWhenRun: Bool = true

  @MainActor
  func perform() async throws -> some IntentResult {
    // Приложение заберёт флаг при открытии и покажет SOS.
    NoSmokeShared.defaults?.set(true, forKey: NoSmokeShared.pendingSosKey)
    return .result()
  }
}
