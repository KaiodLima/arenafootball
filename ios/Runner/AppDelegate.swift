import CoreImage
import Flutter
import UIKit
import UserNotifications
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Notificações em primeiro plano e toques (firebase_messaging / flutter_local_notifications).
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ArenaBackgroundRemover") {
      BackgroundRemoverChannel.register(messenger: registrar.messenger())
    }
  }
}

/// Recorte do atleta (foto sem fundo) pela Vision do iOS 17+
/// (`VNGenerateForegroundInstanceMaskRequest`). Recebe a foto (JPEG já na
/// orientação certa) e devolve o PNG com transparência cortado na pessoa.
/// iOS 15–16: erro `unsupported` (o app usa o ML Kit Selfie Segmentation).
enum BackgroundRemoverChannel {
  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "arena/background_remover", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "removeBackground" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard #available(iOS 17.0, *) else {
        result(FlutterError(code: "unsupported", message: "Vision exige iOS 17", details: nil))
        return
      }
      guard let args = call.arguments as? [String: Any],
            let bytes = args["bytes"] as? FlutterStandardTypedData else {
        result(nil)
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let png = cutout(bytes.data)
        DispatchQueue.main.async {
          result(png.map { FlutterStandardTypedData(bytes: $0) })
        }
      }
    }
  }

  @available(iOS 17.0, *)
  private static func cutout(_ data: Data) -> Data? {
    guard let image = UIImage(data: data), let cgImage = image.cgImage else { return nil }
    let handler = VNImageRequestHandler(cgImage: cgImage, orientation: .up, options: [:])
    let request = VNGenerateForegroundInstanceMaskRequest()
    do {
      try handler.perform([request])
      guard let observation = request.results?.first, !observation.allInstances.isEmpty else { return nil }
      let buffer = try observation.generateMaskedImage(
        ofInstances: observation.allInstances,
        from: handler,
        croppedToInstancesExtent: true
      )
      let masked = CIImage(cvPixelBuffer: buffer)
      let context = CIContext()
      guard let output = context.createCGImage(masked, from: masked.extent) else { return nil }
      return UIImage(cgImage: output).pngData()
    } catch {
      return nil
    }
  }
}
