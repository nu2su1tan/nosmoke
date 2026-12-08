import AppIntents
import SwiftUI
import WidgetKit

/// Кнопка «SOS» в Пункте управления и на экране блокировки (iOS 18).
@available(iOS 18.0, *)
struct SosControl: ControlWidget {
  var body: some ControlWidgetConfiguration {
    StaticControlConfiguration(kind: "kz.nosmoke.app.sos") {
      ControlWidgetButton(action: OpenSosIntent()) {
        Label("SOS", systemImage: "wind")
      }
    }
    .displayName("NoSmoke SOS")
    .description("Breathing and a 5-minute timer for a craving.")
  }
}
