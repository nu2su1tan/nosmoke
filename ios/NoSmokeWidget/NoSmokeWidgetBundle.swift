import SwiftUI
import WidgetKit

@main
struct NoSmokeWidgetBundle: WidgetBundle {
  var body: some Widget {
    NoSmokeWidget()
    SosLiveActivity()
    if #available(iOS 18.0, *) {
      SosControl()
    }
  }
}
