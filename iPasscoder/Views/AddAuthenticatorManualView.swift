//
//  AddAuthenticatorManualView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/23/25.
//


// iPasscoder/Views/AddAuthenticatorManualView.swift

import SwiftUI

struct AddAuthenticatorManualView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var passwordStore: PasswordStore

    @State private var issuer: String = ""
    @State private var accountName: String = ""
    @State private var secretKey: String = ""
    @State private var algorithm: TOTPGenerator.Algorithm = .sha1
    @State private var digits: Int = 6
    
    @State private var showInvalidKeyAlert = false


    private var isFormValid: Bool {
        !issuer.trimmingCharacters(in: .whitespaces).isEmpty &&
        !accountName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !secretKey.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Account Details")) {
                    TextField("Issuer (e.g., Google)", text: $issuer)
                    TextField("Account Name (e.g., user@example.com)", text: $accountName)
                }

                Section(header: Text("Secret Key"), footer: Text("Enter the secret key provided by the service. It is case-insensitive and should not contain spaces.")) {
                    TextField("Secret Key", text: $secretKey)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }
                
                Section(header: Text("Configuration")) {
                    Picker("Algorithm", selection: $algorithm) {
                        Text("SHA1").tag(TOTPGenerator.Algorithm.sha1)
                        Text("SHA256").tag(TOTPGenerator.Algorithm.sha256)
                        Text("SHA512").tag(TOTPGenerator.Algorithm.sha512)
                    }
                    
                    Picker("Digits", selection: $digits) {
                        Text("6 Digits").tag(6)
                        Text("8 Digits").tag(8)
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Add Account Manually")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveAccount()
                    }
                    .disabled(!isFormValid)
                }
            }
            // --- CORRECTION: Improved alert message ---
            .alert("Invalid Secret Key", isPresented: $showInvalidKeyAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("The secret key is invalid. Please ensure it is the correct key provided by your service and is not a repeating pattern.")
            }
        }
    }

    private func saveAccount() {
        let cleanSecret = secretKey.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: " ", with: "")
        
        // --- CORRECTION: Added entropy check to ensure the key is not a repeating pattern ---
        guard cleanSecret.count >= 16,
              let decodedData = base32DecodeToData(cleanSecret),
              decodedData.count >= 10,
              Set(decodedData).count > 1 // This ensures not all bytes are the same
        else {
            showInvalidKeyAlert = true
            return
        }
        
        let newAccount = PasswordStore.TwoFactorAuthAccount(
            id: UUID(),
            issuer: issuer.trimmingCharacters(in: .whitespacesAndNewlines),
            accountName: accountName.trimmingCharacters(in: .whitespacesAndNewlines),
            secretKey: cleanSecret,
            createdAt: Date(),
            algorithm: algorithm,
            digits: digits
        )
        passwordStore.add(twoFactorAccount: newAccount)
        presentationMode.wrappedValue.dismiss()
    }
}











