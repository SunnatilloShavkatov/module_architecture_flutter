import StoreKit
import UIKit

/// The App Store review prompt and the store page of the app.
@MainActor
enum InAppReview {
    static var activeScene: UIWindowScene? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
    }

    static func request() throws {
        guard let scene = activeScene else {
            throw PlatformMethodsError(code: "REVIEW_UNAVAILABLE", message: "No active window scene")
        }
        SKStoreReviewController.requestReview(in: scene)
    }

    static func openStoreListing(appStoreId: String?) async throws {
        // Digits only: the id becomes part of the URL.
        guard let appStoreId, !appStoreId.isEmpty, appStoreId.allSatisfy({ $0.isASCII && $0.isNumber }) else {
            throw PlatformMethodsError(code: "APP_STORE_ID_MISSING", message: "A numeric appStoreId is required on iOS")
        }
        for prefix in ["itms-apps://itunes.apple.com", "https://apps.apple.com"] {
            if let url = URL(string: "\(prefix)/app/id\(appStoreId)?action=write-review"),
               await UIApplication.shared.open(url) {
                return
            }
        }
        throw PlatformMethodsError(code: "STORE_LISTING_OPEN_FAILED", message: "Failed to open the App Store listing")
    }
}
