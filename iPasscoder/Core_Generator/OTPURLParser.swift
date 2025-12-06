//
//  OTPURLParser.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/23/25.
//


// iPasscoder/Core_Generator/OTPURLParser.swift

import Foundation

struct OTPURLParser {
    static func parse(from urlString: String) -> PasswordStore.TwoFactorAuthAccount? {
        guard let url = URL(string: urlString),
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              components.scheme == "otpauth",
              let queryItems = components.queryItems else {
            return nil
        }

        var secret: String?
        var issuer: String?
        var accountName = ""
        // --- IMPROVEMENT: Set default algorithm and digits ---
        var algorithm: TOTPGenerator.Algorithm = .sha1
        var digits: Int = 6

        if let label = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/")) as String?, !label.isEmpty {
            let labelComponents = label.split(separator: ":").map { String($0) }
            if labelComponents.count > 1 {
                issuer = labelComponents[0]
                accountName = labelComponents[1].trimmingCharacters(in: .whitespaces)
            } else {
                accountName = label
            }
        }

        for item in queryItems {
            guard let value = item.value else { continue }
            switch item.name.lowercased() {
            case "secret":
                secret = value
            case "issuer":
                issuer = value
            // --- IMPROVEMENT: Parse algorithm and digits ---
            case "algorithm":
                switch value.lowercased() {
                case "sha256": algorithm = .sha256
                case "sha512": algorithm = .sha512
                default: algorithm = .sha1
                }
            case "digits":
                if let digitCount = Int(value) {
                    digits = digitCount
                }
            default:
                continue
            }
        }
        
        let finalIssuer = issuer ?? "Unknown Issuer"

        guard let secretKey = secret else {
            return nil
        }

        return PasswordStore.TwoFactorAuthAccount(
            id: UUID(),
            issuer: finalIssuer,
            accountName: accountName,
            secretKey: secretKey,
            createdAt: Date(),
            algorithm: algorithm, // Store the parsed algorithm
            digits: digits         // Store the parsed digit count
        )
    }
}
