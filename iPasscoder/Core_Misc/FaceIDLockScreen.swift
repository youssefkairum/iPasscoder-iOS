//
//  FaceIDLockScreen.swift
//  iPasscoder
//
//  Created by Youssef Keram on 5/30/25.
//

import SwiftUI
import LocalAuthentication

struct FaceIDLockScreen: View {
    var onUnlock: () -> Void
    var onError: (String) -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "faceid")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            Text("Unlock iPasscoder")
                .font(.title)
                .padding(.bottom, 8)
            ProgressView()
        }
        .onAppear {
            authenticate()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground).ignoresSafeArea())
    }

    func authenticate() {
        let context = LAContext()
        var error: NSError?
        let reason = "Authenticate to access your Passcodes."

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authError in
                DispatchQueue.main.async {
                    if success {
                        onUnlock()
                    } else {
                        onError(authError?.localizedDescription ?? "Failed to authenticate.")
                    }
                }
            }
        } else {
            DispatchQueue.main.async {
                onError(error?.localizedDescription ?? "Face ID / Touch ID not available.")
            }
        }
    }
}
