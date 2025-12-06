// iPasscoder/Core_Generator/PasswordStore.swift
//
//  PasswordStore.swift
//  iPasscoder
//
//  Created by Youssef Keram on 5/30/25.
//

import Foundation
import CryptoKit

// MARK: - Security Audit Logic
enum SecurityWarning: String, Hashable {
    case weakPassword = "Weak Passcode"
    case reusedPassword = "Reused Passcode"
    case oldPassword = "Old Passcode"
    case leakedPassword = "Leaked Passcode"
}

struct AuditedPassword: Identifiable {
    let id: UUID
    let name: String
    let warnings: Set<SecurityWarning>
}


// MARK: - ObservableObject to Store Passwords (with persistence and sorting)
class PasswordStore: ObservableObject {
    struct SavedPassword: Identifiable, Codable, Hashable {
        let id: UUID
        var name: String
        let value: String
        let createdAt: Date
        var isFavorite: Bool?
    }

    struct TwoFactorAuthAccount: Identifiable, Codable, Hashable {
        let id: UUID
        let issuer: String
        let accountName: String
        let secretKey: String
        let createdAt: Date
        let algorithm: TOTPGenerator.Algorithm
        let digits: Int

        enum CodingKeys: String, CodingKey {
            case id, issuer, accountName, secretKey, createdAt, algorithm, digits
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            id = try container.decode(UUID.self, forKey: .id)
            issuer = try container.decode(String.self, forKey: .issuer)
            accountName = try container.decode(String.self, forKey: .accountName)
            secretKey = try container.decode(String.self, forKey: .secretKey)
            createdAt = try container.decode(Date.self, forKey: .createdAt)
            algorithm = try container.decodeIfPresent(TOTPGenerator.Algorithm.self, forKey: .algorithm) ?? .sha1
            digits = try container.decodeIfPresent(Int.self, forKey: .digits) ?? 6
        }
        
        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(id, forKey: .id)
            try container.encode(issuer, forKey: .issuer)
            try container.encode(accountName, forKey: .accountName)
            try container.encode(secretKey, forKey: .secretKey)
            try container.encode(createdAt, forKey: .createdAt)
            try container.encode(algorithm, forKey: .algorithm)
            try container.encode(digits, forKey: .digits)
        }
        
        init(id: UUID, issuer: String, accountName: String, secretKey: String, createdAt: Date, algorithm: TOTPGenerator.Algorithm, digits: Int) {
            self.id = id
            self.issuer = issuer
            self.accountName = accountName
            self.secretKey = secretKey
            self.createdAt = createdAt
            self.algorithm = algorithm
            self.digits = digits
        }
    }

    enum PasswordSortOrder: String, CaseIterable {
        case favorites = "Favorites"
        case recent = "Recent"
        case az = "A-Z"
        case za = "Z-A"
    }
    
    @Published var savedPasswords: [SavedPassword] = []
    @Published var twoFactorAccounts: [TwoFactorAuthAccount] = []
    @Published var sortOrder: PasswordSortOrder = .recent

    var sortedPasswords: [SavedPassword] {
        switch sortOrder {
        case .favorites:
            return savedPasswords.sorted { ($0.isFavorite ?? false) && !($1.isFavorite ?? false) }
        case .recent:
            return savedPasswords.sorted { $0.createdAt > $1.createdAt }
        case .az:
            return savedPasswords.sorted { $0.name.lowercased() < $1.name.lowercased() }
        case .za:
            return savedPasswords.sorted { $0.name.lowercased() > $1.name.lowercased() }
        }
    }
    
    var sortedTwoFactorAccounts: [TwoFactorAuthAccount] {
        return twoFactorAccounts.sorted { $0.createdAt > $1.createdAt }
    }
    
    private let keychain = KeychainHelper.shared

    init() {
        load()
    }

    func runSecurityAudit() async throws -> [AuditedPassword] {
        var auditedPasswords: [AuditedPassword] = []
        let passwordValues = savedPasswords.map { $0.value }
        let reusedPasswords = Set(passwordValues.filter { (i) in passwordValues.filter({ $0 == i }).count > 1 })

        for password in savedPasswords {
            var warnings = Set<SecurityWarning>()
            
            let strength = PasswordStrengthEvaluator.evaluate(password: password.value)
            if strength == .veryWeak || strength == .weak {
                warnings.insert(.weakPassword)
            }
            
            if reusedPasswords.contains(password.value) {
                warnings.insert(.reusedPassword)
            }
            
            if let oneYearAgo = Calendar.current.date(byAdding: .year, value: -1, to: Date()),
               password.createdAt < oneYearAgo {
                warnings.insert(.oldPassword)
            }

            if try await isPasswordPwned(password: password.value) {
                warnings.insert(.leakedPassword)
            }
            
            if !warnings.isEmpty {
                auditedPasswords.append(AuditedPassword(id: password.id, name: password.name, warnings: warnings))
            }
        }
        
        return auditedPasswords
    }
    
    private func isPasswordPwned(password: String) async throws -> Bool {
        guard let passwordData = password.data(using: .utf8) else { return false }
        
        let hash = Insecure.SHA1.hash(data: passwordData)
        let hexString = hash.map { String(format: "%02hhx", $0) }.joined().uppercased()
        
        let prefix = String(hexString.prefix(5))
        let suffix = String(hexString.suffix(from: hexString.index(hexString.startIndex, offsetBy: 5)))
        
        guard let url = URL(string: "https://api.pwnedpasswords.com/range/\(prefix)") else { return false }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let responseString = String(data: data, encoding: .utf8) else { return false }
            
        let lines = responseString.split(separator: "\r\n")
        for line in lines {
            let components = line.split(separator: ":")
            if let firstComponent = components.first, firstComponent == suffix {
                return true
            }
        }
        
        return false
    }

    // --- Password Management ---
    func add(name: String, value: String) -> Bool {
        guard !name.isEmpty, !value.isEmpty else { return false }
        if savedPasswords.contains(where: { $0.name.caseInsensitiveCompare(name) == .orderedSame || $0.value == value }) {
            return false
        }

        let newPwd = SavedPassword(id: UUID(), name: name, value: value, createdAt: Date(), isFavorite: false)
        savedPasswords.insert(newPwd, at: 0)
        save()
        return true
    }
    
    func toggleFavorite(for password: SavedPassword) {
        if let index = savedPasswords.firstIndex(where: { $0.id == password.id }) {
            if savedPasswords[index].isFavorite == nil {
                savedPasswords[index].isFavorite = true
            } else {
                savedPasswords[index].isFavorite?.toggle()
            }
            save()
        }
    }

    func remove(at offsets: IndexSet, from currentList: [SavedPassword]) {
        let idsToDelete = offsets.map { currentList[$0].id }
        savedPasswords.removeAll { idsToDelete.contains($0.id) }
        save()
    }
    
    func remove(password: SavedPassword) {
        savedPasswords.removeAll { $0.id == password.id }
        save()
    }
    
    func isNameDuplicate(_ name: String, excluding currentPassword: SavedPassword) -> Bool {
        savedPasswords.contains {
            $0.id != currentPassword.id && $0.name.caseInsensitiveCompare(name) == .orderedSame
        }
    }
    
    func update(password: SavedPassword, with newName: String) -> Bool {
        guard !newName.trimmingCharacters(in: .whitespaces).isEmpty,
              !isNameDuplicate(newName, excluding: password) else {
            return false
        }
        
        if let index = savedPasswords.firstIndex(where: { $0.id == password.id }) {
            savedPasswords[index].name = newName
            save()
            return true
        }
        return false
    }

    func merge(importedPasswords: [SavedPassword]) {
        let existingValues = Set(savedPasswords.map { $0.value })
        let newPasswords = importedPasswords.filter { !existingValues.contains($0.value) }
        
        savedPasswords.append(contentsOf: newPasswords)
        save()
    }

    // --- 2FA Account Management ---
    func add(twoFactorAccount: TwoFactorAuthAccount) {
        twoFactorAccounts.insert(twoFactorAccount, at: 0)
        save()
    }

    func remove(twoFactorAccount: TwoFactorAuthAccount) {
        twoFactorAccounts.removeAll { $0.id == twoFactorAccount.id }
        save()
    }
    
    // --- NEW: Delete all data ---
        func deleteAllData() {
            savedPasswords.removeAll()
            twoFactorAccounts.removeAll()
            save()
        }
    
    // --- Persistence ---
    func save() {
        do {
            let passwordData = try JSONEncoder().encode(savedPasswords)
            if !keychain.save(passwordData, for: "passwordList") {
                 print("Error saving passwords to keychain")
            }
            
            let twoFactorData = try JSONEncoder().encode(twoFactorAccounts)
            if !keychain.save(twoFactorData, for: "2fa_accounts") {
                print("Error saving 2FA accounts to keychain")
            }
        } catch {
            print("Error encoding data: \(error)")
        }
    }

    private func load() {
        if let passwordData = keychain.read(for: "passwordList") {
            do {
                savedPasswords = try JSONDecoder().decode([SavedPassword].self, from: passwordData)
            } catch {
                print("Error decoding passwords: \(error)")
            }
        }
        
        if let twoFactorData = keychain.read(for: "2fa_accounts") {
            do {
                twoFactorAccounts = try JSONDecoder().decode([TwoFactorAuthAccount].self, from: twoFactorData)
            } catch {
                print("Error decoding 2FA accounts: \(error)")
            }
        }
    }
}
