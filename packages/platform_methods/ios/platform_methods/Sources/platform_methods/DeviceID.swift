import Foundation
import Security
import UIKit

/// `identifierForVendor`, kept in the keychain so it survives a reinstall.
enum DeviceID {
    private static let query: [CFString: Any] = [
        kSecClass: kSecClassGenericPassword,
        kSecAttrService: Bundle.main.bundleIdentifier ?? "uz.plugin.platform_methods",
        kSecAttrAccount: "app_set_id",
    ]

    static func read() async throws -> String {
        if let stored = load(), !stored.isEmpty {
            return stored
        }
        guard let vendorId = await UIDevice.current.identifierForVendor?.uuidString, save(vendorId) else {
            throw PlatformMethodsError(code: "UNAVAILABLE", message: "Device ID not available")
        }
        return vendorId
    }

    private static func load() -> String? {
        var result: AnyObject?
        let search = query.merging([kSecReturnData: true, kSecMatchLimit: kSecMatchLimitOne]) { $1 }
        guard SecItemCopyMatching(search as CFDictionary, &result) == errSecSuccess, let data = result as? Data else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    private static func save(_ value: String) -> Bool {
        SecItemDelete(query as CFDictionary)
        let item = query.merging([
            kSecValueData: Data(value.utf8),
            kSecAttrAccessible: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]) { $1 }
        return SecItemAdd(item as CFDictionary, nil) == errSecSuccess
    }
}
