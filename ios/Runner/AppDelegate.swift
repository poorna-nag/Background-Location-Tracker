import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let batteryChannelName = "com.example.background_location_tracker/battery"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let messenger = engineBridge.applicationRegistrar.messenger()
    let batteryChannel = FlutterMethodChannel(
      name: batteryChannelName,
      binaryMessenger: messenger
    )

    batteryChannel.setMethodCallHandler { [weak self] (call, result) in
      guard call.method == "getBatteryLevel" else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.getBatteryLevel(result: result)
    }
  }

  private func getBatteryLevel(result: FlutterResult) {
    let device = UIDevice.current
    device.isBatteryMonitoringEnabled = true
    let level = device.batteryLevel
    if level < 0 {
      // batteryLevel is -1 on the iOS Simulator (no battery hardware).
      #if targetEnvironment(simulator)
        result(100)
      #else
        result(FlutterError(
          code: "UNAVAILABLE",
          message: "Battery level not available.",
          details: nil
        ))
      #endif
    } else {
      result(Int(level * 100))
    }
  }
}
