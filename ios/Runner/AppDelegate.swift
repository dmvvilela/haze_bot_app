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
