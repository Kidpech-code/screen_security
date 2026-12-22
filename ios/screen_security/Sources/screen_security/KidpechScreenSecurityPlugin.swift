import Flutter
import UIKit

class SecureTextField: UITextField {
  override var canBecomeFirstResponder: Bool { return false }
}

public class KidpechScreenSecurityPlugin: NSObject, FlutterPlugin {
  private var secureTextField: SecureTextField?
  private var secureView: UIView?
  private weak var protectedView: UIView?
  private var isSecurityEnabled = false
  private let windowProvider: () -> UIWindow?
  private let viewControllerProvider: () -> UIViewController?
  private let secureContainer: (UIView) -> UIView?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "kidpech_screen_security", binaryMessenger: registrar.messenger())
    // The registrar knows this engine's view controller, also in add-to-app hosts
    // and under navigation/tab controllers where it is not the window's root.
    let instance = KidpechScreenSecurityPlugin(
      windowProvider: KidpechScreenSecurityPlugin.resolveActiveWindow,
      viewControllerProvider: { [weak registrar] in registrar?.viewController })
    registrar.addMethodCallDelegate(instance, channel: channel)
    registrar.addApplicationDelegate(instance)
  }

  public override convenience init() {
    self.init(windowProvider: KidpechScreenSecurityPlugin.resolveActiveWindow)
  }

  init(
    windowProvider: @escaping () -> UIWindow?,
    viewControllerProvider: @escaping () -> UIViewController? = { nil },
    secureContainer: @escaping (UIView) -> UIView? = KidpechScreenSecurityPlugin.resolveSecureContainer
  ) {
    self.windowProvider = windowProvider
    self.viewControllerProvider = viewControllerProvider
    self.secureContainer = secureContainer
    super.init()
    setupObservers()
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "enableScreenSecurity": enableScreenSecurity(result: result)
    case "disableScreenSecurity": disableScreenSecurity(result: result)
    default: result(FlutterMethodNotImplemented)
    }
  }

  private func enableScreenSecurity(result: @escaping FlutterResult) {
    DispatchQueue.main.async {
      guard let flutterView = self.flutterView(), flutterView.window != nil else {
        result(FlutterError(code: "NO_WINDOW", message: "Cannot find active window", details: nil))
        return
      }
      guard self.attachSecureLayer(to: flutterView) else {
        result(
          FlutterError(
            code: "SECURE_LAYER_UNAVAILABLE",
            message: "Cannot find the secure text field layer on this iOS version",
            details: nil))
        return
      }
      self.isSecurityEnabled = true
      result(nil)
    }
  }

  private func disableScreenSecurity(result: @escaping FlutterResult) {
    DispatchQueue.main.async {
      guard self.isSecurityEnabled else { return result(nil) }
      self.isSecurityEnabled = false
      self.restoreFlutterView()
      result(nil)
    }
  }

  /// Hosts `flutterView` inside a secure text field placed where the view was.
  /// Returns false, leaving the hierarchy untouched, if no secure layer is found.
  private func attachSecureLayer(to flutterView: UIView) -> Bool {
    if let container = secureView, flutterView.superview === container { return true }
    cleanupSecureViews()
    guard let host = flutterView.superview else { return false }

    let field = SecureTextField(frame: flutterView.frame)
    field.isSecureTextEntry = true
    field.isUserInteractionEnabled = true
    field.backgroundColor = .clear
    field.textColor = .clear
    field.text = " "
    field.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    host.insertSubview(field, aboveSubview: flutterView)
    field.setNeedsLayout()
    field.layoutIfNeeded()

    guard let container = secureContainer(field) else {
      field.removeFromSuperview()
      return false
    }
    container.isUserInteractionEnabled = true
    container.addSubview(flutterView)
    flutterView.frame = container.bounds
    flutterView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    secureTextField = field
    secureView = container
    protectedView = flutterView
    return true
  }

  /// Puts the Flutter view back where the secure text field was.
  private func restoreFlutterView() {
    if let flutterView = protectedView, let field = secureTextField, let host = field.superview,
      flutterView.superview === secureView
    {
      host.insertSubview(flutterView, belowSubview: field)
      flutterView.frame = field.frame
      flutterView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    }
    cleanupSecureViews()
  }

  static func resolveSecureContainer(in field: UIView) -> UIView? {
    // shortcut: matches private UIKit class names; a rename makes enable fail closed
    // with SECURE_LAYER_UNAVAILABLE rather than report protection that is not there.
    return field.subviews.first { subview in
      let className = String(describing: type(of: subview))
      return className.contains("TextLayoutCanvasView") || className.contains("TextFieldCanvasView")
        || className.contains("Secure")
    }
  }

  private func cleanupSecureViews() {
    secureTextField?.removeFromSuperview()
    secureTextField = nil
    secureView = nil
    protectedView = nil
  }

  private func flutterView() -> UIView? {
    if let view = viewControllerProvider()?.viewIfLoaded { return view }
    // Fallback when the registrar has no view controller (e.g. headless at registration).
    return (windowProvider()?.rootViewController as? FlutterViewController)?.view
  }

  private static func resolveActiveWindow() -> UIWindow? {
    // `delegate?.window` is `UIWindow??`; `?? nil` flattens it so a delegate
    // with a nil window falls through to the scene-based lookup below.
    if let window = UIApplication.shared.delegate?.window ?? nil {
      return window
    }
    // Modern fallback via UIWindowScene (avoids deprecated UIApplication.shared.windows)
    if #available(iOS 15.0, *) {
      return UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .first { $0.activationState == .foregroundActive }?
        .keyWindow
    }
    return UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }
  }

  private func setupObservers() {
    NotificationCenter.default.addObserver(
      self, selector: #selector(handleAppLifecycle),
      name: UIApplication.didBecomeActiveNotification, object: nil)
  }

  @objc private func handleAppLifecycle() {
    guard isSecurityEnabled else { return }
    DispatchQueue.main.async {
      if let flutterView = self.flutterView(), flutterView.window != nil {
        _ = self.attachSecureLayer(to: flutterView)
      }
    }
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
    cleanupSecureViews()
  }
}
