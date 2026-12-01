import Foundation
import Security
import UIKit

class DeviceIDManager {

    private struct Constants {
        static let deviceIdKey = "app_set_id"
        static let defaultBundleId = "uz.plugin.platform_methods"
    }

    enum DeviceIDError: Error {
        case vendorIdUnavailable
        case keychainSaveFailed
        case keychainReadFailed
    }

    func getAppSetID() async throws -> String {
        let service = Bundle.main.bundleIdentifier ?? Constants.defaultBundleId

        let storedID = await Task.detached(priority: .utility) {
            self.keychainRead(service: service, key: Constants.deviceIdKey)
        }.value
        if let storedID, !storedID.isEmpty {
            return storedID
        }

        let vendorId = await MainActor.run {
            UIDevice.current.identifierForVendor?.uuidString
        }
        guard let vendorId else {
            throw DeviceIDError.vendorIdUnavailable
        }

        let saved = await Task.detached(priority: .utility) {
            self.keychainWrite(service: service, key: Constants.deviceIdKey, value: vendorId)
        }.value
        if saved {
            return vendorId
        } else {
            throw DeviceIDError.keychainSaveFailed
        }
    }

    private func keychainRead(service: String, key: String) -> String? {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: key,
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne,
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return nil
        }
        return value
    }

    private func keychainWrite(service: String, key: String, value: String) -> Bool {
        guard let data = value.data(using: .utf8) else { return false }
        let baseQuery: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: key,
        ]
        SecItemDelete(baseQuery as CFDictionary)

        var addQuery = baseQuery
        addQuery[kSecValueData] = data
        addQuery[kSecAttrAccessible] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        return SecItemAdd(addQuery as CFDictionary, nil) == errSecSuccess
    }
}
