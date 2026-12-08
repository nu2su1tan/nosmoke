import SwiftUI

private let sosRed = Color(red: 0.89, green: 0.07, blue: 0.17)

struct ContentView: View {
  @EnvironmentObject var store: WatchStore

  var body: some View {
    ScrollView {
      VStack(spacing: 10) {
        VStack(spacing: 0) {
          Text(store.title).font(.footnote).foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
          Text(store.value).font(.system(size: 48, weight: .heavy)).minimumScaleFactor(0.5)
            .lineLimit(1)
          Text(store.unit).font(.headline)
          if !store.subtitle.isEmpty {
            Text(store.subtitle).font(.caption2).foregroundStyle(.secondary)
              .multilineTextAlignment(.center)
          }
          if !store.hasData {
            Text("Open NoSmoke on your iPhone").font(.caption2).foregroundStyle(.secondary)
              .multilineTextAlignment(.center)
          }
        }
        NavigationLink {
          BreathingView()
        } label: {
          Label(store.sos, systemImage: "wind").font(.headline)
            .frame(maxWidth: .infinity)
        }
        .tint(sosRed)
        .buttonStyle(.borderedProminent)
      }
    }
  }
}
