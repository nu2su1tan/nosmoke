import AppIntents

/// Фразы для Siri и готовая команда в «Командах» (её же можно назначить
/// на кнопку «Действие»).
@available(iOS 16.0, *)
struct NoSmokeShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: OpenSosIntent(),
      phrases: [
        "I want to smoke in \(.applicationName)",
        "Open SOS in \(.applicationName)",
        "\(.applicationName) SOS",
      ],
      shortTitle: "SOS",
      systemImageName: "wind"
    )
  }
}
