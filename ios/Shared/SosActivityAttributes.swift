import Foundation
#if canImport(ActivityKit)
import ActivityKit

/// Live Activity SOS: обратный отсчёт тяги на экране блокировки и в
/// Dynamic Island. Тексты приходят из Flutter уже переведёнными.
@available(iOS 16.1, *)
struct SosActivityAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    /// Когда тяга, скорее всего, ослабнет.
    var endsAt: Date
  }

  /// «Тяга ослабнет через»
  var title: String
  /// Причина бросить, своими словами.
  var reason: String
}
#endif
