import Foundation
import WatchConnectivity

/// Передаёт на Apple Watch то же, что показывает виджет: дни, сэкономлено.
final class WatchBridge: NSObject, WCSessionDelegate {
  static let shared = WatchBridge()

  private var pending: [String: Any]?

  func activate() {
    guard WCSession.isSupported() else { return }
    WCSession.default.delegate = self
    WCSession.default.activate()
  }

  func send(_ context: [String: Any]) {
    guard WCSession.isSupported() else { return }
    let s = WCSession.default
    guard s.activationState == .activated else {
      pending = context
      return
    }
    guard s.isPaired, s.isWatchAppInstalled else { return }
    try? s.updateApplicationContext(context)
  }

  func session(
    _ session: WCSession, activationDidCompleteWith state: WCSessionActivationState,
    error: Error?
  ) {
    if state == .activated, let p = pending {
      pending = nil
      send(p)
    }
  }

  func sessionDidBecomeInactive(_ session: WCSession) {}

  func sessionDidDeactivate(_ session: WCSession) {
    WCSession.default.activate()
  }
}
