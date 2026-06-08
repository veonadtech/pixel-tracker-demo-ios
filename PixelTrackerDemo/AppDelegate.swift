import UIKit
import PixelTracker

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // ─── Initialize PixelTracker SDK ───────────────────────────────────
        PixelTracker.initialize(
            baseURL: "https://pixel-tracker.veonadtech.com/v1/pixel-event",
            isDebugMode: true
        ) { result in
            switch result {
            case .success:
                print("✅ PixelTracker SDK initialized successfully")
            case .failure(let error):
                print("❌ PixelTracker SDK initialization failed: \(error.localizedDescription)")
            }
        }

        // ─── Window setup ──────────────────────────────────────────────────
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = UINavigationController(rootViewController: ViewController())
        window?.makeKeyAndVisible()

        return true
    }

    func applicationWillTerminate(_ application: UIApplication) {
        PixelTracker.shutdown()
    }
}
