import SwiftUI

@main
struct NoSmokeWatchApp: App {
  @StateObject private var store = WatchStore()

  var body: some Scene {
    WindowGroup {
      NavigationStack {
        ContentView()
      }
      .environmentObject(store)
    }
  }
}
