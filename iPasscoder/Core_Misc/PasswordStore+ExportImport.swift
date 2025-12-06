//
//  PasswordStore+ExportImport.swift
//  iPasscoder
//
//  Created by Youssef Keram on 5/30/25.
//
//  PasswordStore+ExportImport.swift
//  iPasscoder
//
//  Created by Youssef Keram on 5/30/25.
//
import Foundation
import SwiftUI
import UIKit
import CryptoKit

extension PasswordStore {
    // Encrypts data using AES-GCM with a user-provided passphrase.
    func encrypt(data: Data, with passphrase: String) throws -> Data? {
        let salt = "iPasscoderSalt".data(using: .utf8)!
        
        // 1. Derive a key from the passphrase.
        let derivedKey = HKDF<SHA256>.deriveKey(
            inputKeyMaterial: SymmetricKey(data: passphrase.data(using: .utf8)!),
            salt: salt,
            outputByteCount: 32 // 256 bits for AES-256
        )

        // 2. Use the derived key material to create a symmetric encryption key.
        let key = SymmetricKey(data: derivedKey)

        // 3. Encrypt the data.
        let sealedBox = try AES.GCM.seal(data, using: key)
        
        // 4. Return the combined encrypted data.
        return sealedBox.combined
    }

    // Decrypts data using AES-GCM with a user-provided passphrase.
    func decrypt(data: Data, with passphrase: String) throws -> Data? {
        let salt = "iPasscoderSalt".data(using: .utf8)!
        
        // 1. Re-derive the same key from the passphrase.
        let derivedKey = HKDF<SHA256>.deriveKey(
            inputKeyMaterial: SymmetricKey(data: passphrase.data(using: .utf8)!),
            salt: salt,
            outputByteCount: 32
        )
        
        // 2. Create the symmetric encryption key.
        let key = SymmetricKey(data: derivedKey)
        
        // 3. Re-create the sealed box from the encrypted data.
        let sealedBox = try AES.GCM.SealedBox(combined: data)
        
        // 4. Decrypt the data.
        let decryptedData = try AES.GCM.open(sealedBox, using: key)
        
        return decryptedData
    }
    
    // Add this new import function
    func importPasswords(from fileURL: URL, with passphrase: String, completion: @escaping (Result<Int, Error>) -> Void) {
            do {
                let data = try Data(contentsOf: fileURL)
                guard let decryptedData = try decrypt(data: data, with: passphrase) else {
                    completion(.failure(NSError(domain: "ImportError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to decrypt data."])))
                    return
                }
                
                let importedPasswords = try JSONDecoder().decode([SavedPassword].self, from: decryptedData)
                
                DispatchQueue.main.async {
                    // This will now correctly trigger the UI to update
                    self.merge(importedPasswords: importedPasswords)
                    completion(.success(importedPasswords.count))
                }
            } catch {
                completion(.failure(error))
            }
        }

    func exportPasswords(with passphrase: String, completion: @escaping (Result<URL, Error>) -> Void) {
        do {
            let data = try JSONEncoder().encode(savedPasswords)
            guard let encryptedData = try encrypt(data: data, with: passphrase) else {
                completion(.failure(NSError(domain: "EncryptionError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to encrypt data."])))
                return
            }
            
            let temporaryDirectory = FileManager.default.temporaryDirectory
            let fileName = "iPasscoder_Backup.json.encrypted"
            let fileURL = temporaryDirectory.appendingPathComponent(fileName)

            if FileManager.default.fileExists(atPath: fileURL.path) {
                try FileManager.default.removeItem(at: fileURL)
            }

            try encryptedData.write(to: fileURL)
            completion(.success(fileURL))
        } catch {
            completion(.failure(error))
        }
    }
}

// A helper function to present the share sheet
func showShareSheet(url: URL, source: UIView) {
    let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)

    if let popoverController = activityVC.popoverPresentationController {
        popoverController.sourceView = source
        popoverController.sourceRect = source.bounds
    }

    // Find the current window scene and present the share sheet
    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
       let rootViewController = windowScene.windows.first?.rootViewController {
        rootViewController.present(activityVC, animated: true, completion: nil)
    }
}
