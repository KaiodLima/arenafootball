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
/// Mesmo canal do Android (`BackgroundRemoverPlugin.kt`).
/// - `isSimulator`: o app roda no simulador (lá não há recorte: a Vision
///   compila, mas precisa do Neural Engine do aparelho).
/// - `unsupported`: simulador (`details` = "simulator") ou iOS 15–16 (`details`
///   = "ios"); a arte usa a foto normal.
/// - `no_subject` / `vision_failed`: a Vision rodou e não achou ninguém / falhou
///   (a mensagem diz o motivo).
enum BackgroundRemoverChannel {
  private static var isSimulator: Bool {
    #if targetEnvironment(simulator)
      return true
    #else
      return false
    #endif
  }

  private enum CutoutError: Error {
    case noSubject
    case failed(String)
  }

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "arena/background_remover", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "isSimulator":
        result(isSimulator)
      case "removeBackground":
        removeBackground(call, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func removeBackground(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if isSimulator {
      result(FlutterError(code: "unsupported", message: "Recorte indisponível no simulador", details: "simulator"))
      return
    }
    guard #available(iOS 17.0, *) else {
      result(FlutterError(code: "unsupported", message: "Vision exige iOS 17", details: "ios"))
      return
    }
    guard let args = call.arguments as? [String: Any],
          let bytes = args["bytes"] as? FlutterStandardTypedData else {
      result(FlutterError(code: "vision_failed", message: "Foto não recebida", details: nil))
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      let outcome = Result { try cutout(bytes.data) }
      DispatchQueue.main.async {
        switch outcome {
        case .success(let png):
          result(FlutterStandardTypedData(bytes: png))
        case .failure(CutoutError.noSubject):
          result(FlutterError(code: "no_subject", message: "Nenhuma pessoa encontrada na foto", details: nil))
        case .failure(CutoutError.failed(let reason)):
          result(FlutterError(code: "vision_failed", message: reason, details: nil))
        case .failure(let error):
          result(FlutterError(code: "vision_failed", message: error.localizedDescription, details: nil))
        }
      }
    }
  }

  @available(iOS 17.0, *)
  private static func cutout(_ data: Data) throws -> Data {
    guard let image = UIImage(data: data), let cgImage = image.cgImage else {
      throw CutoutError.failed("Foto inválida")
    }
    let handler = VNImageRequestHandler(cgImage: cgImage, orientation: .up, options: [:])
    let request = VNGenerateForegroundInstanceMaskRequest()
    try handler.perform([request])
    guard let observation = request.results?.first, !observation.allInstances.isEmpty else {
      throw CutoutError.noSubject
    }
    let buffer = try observation.generateMaskedImage(
      ofInstances: observation.allInstances,
      from: handler,
      croppedToInstancesExtent: true
    )
    let masked = CIImage(cvPixelBuffer: buffer)
    guard let output = CIContext().createCGImage(masked, from: masked.extent),
          let png = UIImage(cgImage: output).pngData() else {
      throw CutoutError.failed("Não foi possível gerar o PNG")
    }
    return png
  }
}
