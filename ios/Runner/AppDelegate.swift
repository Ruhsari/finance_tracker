import Flutter
import UIKit

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  var privacyView: UIView?
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions:
      [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    return super.application(
      application,
      didFinishLaunchingWithOptions: launchOptions
    )
  }
  override func applicationDidEnterBackground(
    _ application: UIApplication
  ) {let blurEffect = UIBlurEffect(style: .light)
    let blurView = UIVisualEffectView(effect: blurEffect)

    blurView.frame = window?.bounds ?? UIScreen.main.bounds

    privacyView = blurView

    window?.addSubview(blurView)
  }

  override func applicationWillEnterForeground(
    _ application: UIApplication
  ) {

    privacyView?.removeFromSuperview()
    privacyView = nil
  }
}
