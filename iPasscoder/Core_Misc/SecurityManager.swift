//
//  SecurityManager.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/23/25.
//


import Foundation
import UIKit

// A simple security manager to add layers of protection.
class SecurityManager {
    static let shared = SecurityManager()
    
    // A non-obvious key for storing our premium status in the Keychain.
    private let keychainService = "com.youssefkeram.iPasscoder.StatusService"
    private let keychainAccount = "PremiumUserStatus"
    private let premiumFlagValue = "iPasscoder_Premium_Active_77" // An obfuscated value for "true"

    private init() {}

    /// Checks for common signs of a jailbroken device.
    /// This is not foolproof but deters casual attackers.
    func isDeviceSecure() -> Bool {
        #if targetEnvironment(simulator)
        // We are on the simulator, which can sometimes trigger false positives.
        return true
        #else
        // Check for common jailbreak files.
        let suspiciousPaths = [
            "/usr/sbin/sshd",
            "/Applications/Cydia.app",
            "/Library/MobileSubstrate/MobileSubstrate.dylib",
            "/bin/bash",
            "/usr/sbin/sshd",
            "/etc/apt"
        ]
        for path in suspiciousPaths {
            if FileManager.default.fileExists(atPath: path) {
                return false
            }
        }

        // Check if the app can write outside its sandbox.
        let testString = "JailbreakTest"
        do {
            try testString.write(toFile: "/private/JailbreakTest.txt", atomically: true, encoding: .utf8)
            try FileManager.default.removeItem(atPath: "/private/JailbreakTest.txt")
            return false // App was able to write outside its sandbox.
        } catch {
            // This is the expected behavior on a secure device.
        }
        
        // Check if Cydia URL scheme can be opened.
        if let cydiaURL = URL(string: "cydia://package/com.example.package"),
           UIApplication.shared.canOpenURL(cydiaURL) {
            return false
        }

        return true
        #endif
    }
    
    /// Securely sets the premium status in the Keychain.
    func setPremiumStatus(isPremium: Bool) {
        if isPremium {
            // Save the obfuscated "true" value to the keychain.
            guard let data = premiumFlagValue.data(using: .utf8) else { return }
            // Acknowledge the result to silence the warning.
            _ = KeychainHelper.shared.save(data, for: keychainAccount, service: keychainService)
        } else {
            // Remove the value from the keychain and acknowledge the result.
            _ = KeychainHelper.shared.delete(for: keychainAccount, service: keychainService)
        }
    }
    
    /// Securely checks the premium status from the Keychain.
    func isPremium() -> Bool {
        if let data = KeychainHelper.shared.read(for: keychainAccount, service: keychainService),
           let storedValue = String(data: data, encoding: .utf8) {
            // Check if the stored value matches our obfuscated "true" value.
            return storedValue == premiumFlagValue
        }
        return false
    }
}

// Extend KeychainHelper to support custom services for better organization.
extension KeychainHelper {
    func save(_ data: Data, for account: String, service: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlocked
        ]

        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }

    func read(for account: String, service: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        return (status == errSecSuccess) ? dataTypeRef as? Data : nil
    }

    func delete(for account: String, service: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess
    }
}


