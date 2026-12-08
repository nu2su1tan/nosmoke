import ActivityKit
import SwiftUI
import WidgetKit

private let calmGreen = Color(red: 0.18, green: 0.62, blue: 0.36)

/// Обратный отсчёт тяги на экране блокировки и в Dynamic Island.
struct SosLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: SosActivityAttributes.self) { context in
      HStack(spacing: 14) {
        Image(systemName: "wind").font(.title2).foregroundStyle(calmGreen)
        VStack(alignment: .leading, spacing: 2) {
          Text(context.attributes.title).font(.subheadline).foregroundStyle(.secondary)
          Text(timerInterval: Date.now...context.state.endsAt, countsDown: true)
            .font(.system(size: 34, weight: .bold).monospacedDigit())
          if !context.attributes.reason.isEmpty {
            Text("«\(context.attributes.reason)»").font(.footnote).lineLimit(1)
          }
        }
        Spacer(minLength: 0)
      }
      .padding(16)
      .widgetURL(sosURL)
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          Image(systemName: "wind").font(.title2).foregroundStyle(calmGreen)
        }
        DynamicIslandExpandedRegion(.center) {
          Text(context.attributes.title).font(.subheadline).lineLimit(1)
        }
        DynamicIslandExpandedRegion(.trailing) {
          Text(timerInterval: Date.now...context.state.endsAt, countsDown: true)
            .font(.title3.monospacedDigit()).frame(width: 64)
        }
        DynamicIslandExpandedRegion(.bottom) {
          if !context.attributes.reason.isEmpty {
            Text("«\(context.attributes.reason)»").font(.footnote).lineLimit(1)
          }
        }
      } compactLeading: {
        Image(systemName: "wind").foregroundStyle(calmGreen)
      } compactTrailing: {
        Text(timerInterval: Date.now...context.state.endsAt, countsDown: true)
          .monospacedDigit().frame(width: 44)
      } minimal: {
        Image(systemName: "wind").foregroundStyle(calmGreen)
      }
      .widgetURL(sosURL)
    }
  }
}
