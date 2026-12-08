import SwiftUI
import WatchKit

/// SOS на часах: спокойное дыхание (вдох 4 с, выдох 6 с) с вибрацией на
/// смене фазы и таймер на 5 минут — столько обычно длится тяга.
struct BreathingView: View {
  private static let inhale = 4.0
  private static let cycle = 10.0
  private static let total = 300.0

  @State private var start = Date()
  @State private var lastInhale: Bool?

  var body: some View {
    TimelineView(.animation) { context in
      let t = context.date.timeIntervalSince(start)
      let phase = t.truncatingRemainder(dividingBy: Self.cycle)
      let inhaling = phase < Self.inhale
      let scale = inhaling
        ? 0.55 + 0.45 * (phase / Self.inhale)
        : 1.0 - 0.45 * ((phase - Self.inhale) / (Self.cycle - Self.inhale))
      let left = max(0, Self.total - t)
      VStack(spacing: 6) {
        ZStack {
          Circle().fill(Color.green.opacity(0.25))
          Circle().fill(Color.green.opacity(0.7)).scaleEffect(scale)
          Text(inhaling ? "Inhale" : "Exhale").font(.headline)
        }
        .frame(width: 110, height: 110)
        if left > 0 {
          Text(clock(left)).font(.title3.monospacedDigit())
        } else {
          Text("The craving should ease. Well done!").font(.footnote)
            .multilineTextAlignment(.center)
        }
      }
      .onChange(of: inhaling) { _, now in
        guard lastInhale != now, left > 0 else { return }
        lastInhale = now
        WKInterfaceDevice.current().play(now ? .directionUp : .directionDown)
      }
    }
    .onAppear { start = Date() }
  }

  private func clock(_ s: Double) -> String {
    let v = Int(s.rounded(.up))
    return String(format: "%d:%02d", v / 60, v % 60)
  }
}
