import Foundation
import WatchConnectivity

/// Данные с телефона (те же, что в виджете). Хранятся на часах, чтобы
/// показывать их и без связи с iPhone.
final class WatchStore: NSObject, ObservableObject, WCSessionDelegate {
  private static let key = "nosmoke_watch_v1"

  @Published private(set) var data: [String: String]

  override init() {
    data = UserDefaults.standard.dictionary(forKey: Self.key) as? [String: String] ?? [:]
    super.init()
    guard WCSession.isSupported() else { return }
    WCSession.default.delegate = self
    WCSession.default.activate()
  }

  var title: String { data["title"] ?? "NoSmoke" }
  var value: String { data["value"] ?? "—" }
  var unit: String { data["unit"] ?? "" }
  var subtitle: String { data["subtitle"] ?? "" }
  var sos: String { data["sos"] ?? "SOS" }
  var hasData: Bool { data["value"] != nil }

  private func apply(_ context: [String: Any]) {
    let d = context.compactMapValues { $0 as? String }
    guard !d.isEmpty else { return }
    UserDefaults.standard.set(d, forKey: Self.key)
    DispatchQueue.main.async { self.data = d }
  }

  func session(
    _ session: WCSession, activationDidCompleteWith state: WCSessionActivationState,
    error: Error?
  ) {
    apply(session.receivedApplicationContext)
  }

  func session(_ session: WCSession, didReceiveApplicationContext context: [String: Any]) {
    apply(context)
  }
}
