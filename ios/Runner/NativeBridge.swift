import ActivityKit
import Flutter
import Foundation

/// Канал nosmoke/native: Live Activity SOS, запуск SOS из Siri и
/// Пункта управления, данные для Apple Watch.
enum NativeBridge {
  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "nosmoke/native", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "sosStart":
        startSos(
          title: args["title"] as? String ?? "",
          reason: args["reason"] as? String ?? "",
          seconds: args["seconds"] as? Int ?? 300)
        result(nil)
      case "sosEnd":
        endSos()
        result(nil)
      case "consumePendingSos":
        let d = NoSmokeShared.defaults
        let pending = d?.bool(forKey: NoSmokeShared.pendingSosKey) ?? false
        d?.removeObject(forKey: NoSmokeShared.pendingSosKey)
        result(pending)
      case "updateWatch":
        WatchBridge.shared.send(args)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func startSos(title: String, reason: String, seconds: Int) {
    guard #available(iOS 16.2, *) else { return }
    guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
    endSos()
    let attributes = SosActivityAttributes(title: title, reason: reason)
    let state = SosActivityAttributes.ContentState(
      endsAt: Date().addingTimeInterval(TimeInterval(seconds)))
    _ = try? Activity.request(
      attributes: attributes,
      content: ActivityContent(state: state, staleDate: state.endsAt))
  }

  private static func endSos() {
    guard #available(iOS 16.2, *) else { return }
    for activity in Activity<SosActivityAttributes>.activities {
      Task { await activity.end(nil, dismissalPolicy: .immediate) }
    }
  }
}
