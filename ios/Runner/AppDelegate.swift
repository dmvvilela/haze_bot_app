import CoreHaptics
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let didFinish = super.application(application, didFinishLaunchingWithOptions: launchOptions)
    if let controller = window?.rootViewController as? FlutterViewController {
      AudioToolsPlugin.register(with: controller.binaryMessenger)
    }
    return didFinish
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let appIcon = FlutterMethodChannel(
      name: "haze/app_icon", binaryMessenger: engineBridge.applicationRegistrar.messenger())
    appIcon.setMethodCallHandler { call, result in
      let app = UIApplication.shared
      guard app.supportsAlternateIcons else {
        result(nil)
        return
      }
      switch call.method {
      case "current":
        result(app.alternateIconName ?? "Mint")
      case "select":
        guard let icon = call.arguments as? String, ["Mint", "Midnight"].contains(icon) else {
          result(FlutterError(code: "invalid_icon", message: "Unknown icon", details: nil))
          return
        }
        let name = icon == "Mint" ? nil : icon
        guard name != app.alternateIconName else {
          result(icon)
          return
        }
        app.setAlternateIconName(name) { error in
          DispatchQueue.main.async {
            if let error {
              result(FlutterError(code: "app_icon", message: error.localizedDescription, details: nil))
            } else {
              result(app.alternateIconName ?? "Mint")
            }
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    let feedback = FlutterMethodChannel(
      name: "haze/feedback", binaryMessenger: engineBridge.applicationRegistrar.messenger())
    feedback.setMethodCallHandler { call, result in
      guard call.method == "supportsHaptics" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(CHHapticEngine.capabilitiesForHardware().supportsHaptics)
    }
    let cards = FlutterMethodChannel(
      name: "haze/cards", binaryMessenger: engineBridge.applicationRegistrar.messenger())
    cards.setMethodCallHandler { call, result in
      guard call.method == "directory" else {
        result(FlutterMethodNotImplemented)
        return
      }
      do {
        let files = FileManager.default
        let support = try files.url(
          for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        var directory = support.appendingPathComponent("board-cards", isDirectory: true)
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try directory.setResourceValues(values)
        result(directory.path)
      } catch {
        result(FlutterError(code: "card_directory", message: "Cannot open card storage", details: nil))
      }
    }
  }
}
