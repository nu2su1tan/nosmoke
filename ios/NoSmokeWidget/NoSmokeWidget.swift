import SwiftUI
import WidgetKit

/// Данные, которые записывает Flutter через home_widget (ключи как в
/// WidgetSnapshot.toMap).
struct NoSmokeEntry: TimelineEntry {
  let date: Date
  let title: String
  let value: String
  let unit: String
  let subtitle: String
  let sos: String

  static let placeholder = NoSmokeEntry(
    date: .now, title: "NoSmoke", value: "12", unit: "days",
    subtitle: "", sos: "SOS")

  static func load() -> NoSmokeEntry {
    let d = NoSmokeShared.defaults
    return NoSmokeEntry(
      date: .now,
      title: d?.string(forKey: "title") ?? "NoSmoke",
      value: d?.string(forKey: "value") ?? "—",
      unit: d?.string(forKey: "unit") ?? "",
      subtitle: d?.string(forKey: "subtitle") ?? "",
      sos: d?.string(forKey: "sos") ?? "SOS")
  }
}

struct NoSmokeProvider: TimelineProvider {
  func placeholder(in context: Context) -> NoSmokeEntry { .placeholder }

  func getSnapshot(in context: Context, completion: @escaping (NoSmokeEntry) -> Void) {
    completion(context.isPreview ? .placeholder : .load())
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<NoSmokeEntry>) -> Void) {
    // Flutter обновляет виджет сам; раз в час подстраховываемся на смену дня.
    let next = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now
    completion(Timeline(entries: [.load()], policy: .after(next)))
  }
}

/// nosmoke://sos?homeWidget — home_widget передаст ссылку во Flutter.
let sosURL = URL(string: "nosmoke://sos?homeWidget")!

private let sosRed = Color(red: 0.89, green: 0.07, blue: 0.17)

struct NoSmokeWidgetView: View {
  @Environment(\.widgetFamily) var family
  let entry: NoSmokeEntry

  var body: some View {
    switch family {
    case .accessoryCircular:
      ZStack {
        AccessoryWidgetBackground()
        VStack(spacing: 0) {
          Text(entry.value).font(.system(size: 20, weight: .bold)).minimumScaleFactor(0.5)
          Text(entry.unit).font(.system(size: 10)).lineLimit(1).minimumScaleFactor(0.6)
        }
      }
      .widgetURL(sosURL)
    case .accessoryRectangular:
      VStack(alignment: .leading, spacing: 1) {
        Text(entry.title).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
        Text("\(entry.value) \(entry.unit)").font(.headline).lineLimit(1)
        Text(entry.subtitle).font(.caption2).lineLimit(1)
      }
      .widgetURL(sosURL)
    case .accessoryInline:
      Text("\(entry.value) \(entry.unit) · \(entry.title)")
    case .systemMedium:
      HStack(alignment: .center, spacing: 16) {
        counter
        Spacer(minLength: 0)
        Link(destination: sosURL) {
          VStack(spacing: 6) {
            Image(systemName: "wind").font(.title2)
            Text(entry.sos).font(.footnote.weight(.semibold))
              .multilineTextAlignment(.center).lineLimit(2)
          }
          .foregroundStyle(.white)
          .frame(width: 110, height: 110)
          .background(sosRed, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
      }
    default:
      VStack(alignment: .leading, spacing: 0) {
        counter
        Spacer(minLength: 4)
        Text(entry.sos).font(.caption.weight(.semibold)).foregroundStyle(.white)
          .padding(.horizontal, 10).padding(.vertical, 5)
          .background(sosRed, in: Capsule())
      }
      .widgetURL(sosURL)
    }
  }

  private var counter: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(entry.title).font(.caption).foregroundStyle(.secondary).lineLimit(1)
      Text(entry.value).font(.system(size: 44, weight: .heavy)).minimumScaleFactor(0.5).lineLimit(1)
      Text(entry.unit).font(.subheadline.weight(.semibold)).lineLimit(1)
      if !entry.subtitle.isEmpty {
        Text(entry.subtitle).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
      }
    }
  }
}

struct NoSmokeWidget: Widget {
  /// Имя совпадает с HomeWidgetService.iosWidget во Flutter.
  let kind = "NoSmokeWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: NoSmokeProvider()) { entry in
      NoSmokeWidgetView(entry: entry)
        .containerBackground(.fill.tertiary, for: .widget)
    }
    .configurationDisplayName("NoSmoke")
    .description("Smoke-free days and a quick SOS.")
    .supportedFamilies([
      .systemSmall, .systemMedium,
      .accessoryCircular, .accessoryRectangular, .accessoryInline,
    ])
  }
}
