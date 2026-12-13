import UIKit
import Flutter
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // プロファイリングを無効化
    UserDefaults.standard.set(false, forKey: "FLTEnableMetricKit")
    if let mapsKey = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_MAPS_API_KEY") as? String,
       !mapsKey.isEmpty,
       !mapsKey.hasPrefix("$(") {
      GMSServices.provideAPIKey(mapsKey)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "sake_mikke/launcher_icon",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      let application = UIApplication.shared
      if call.method == "isUsingSakeMikke" {
        result(application.supportsAlternateIcons
          ? (application.alternateIconName == "AppIconMikke")
          : nil)
        return
      }
      guard call.method == "useSakeMikke" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard application.supportsAlternateIcons else {
        result(FlutterError(code: "ICON_UNAVAILABLE", message: nil, details: nil))
        return
      }
      if application.alternateIconName == "AppIconMikke" {
        result(nil)
        return
      }
      application.setAlternateIconName("AppIconMikke") { error in
        DispatchQueue.main.async {
          if let error {
            result(FlutterError(code: "ICON_CHANGE_FAILED", message: error.localizedDescription, details: nil))
          } else {
            result(nil)
          }
        }
      }
    }
  }
}
