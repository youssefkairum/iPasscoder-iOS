//
//  ContentView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 5/30/25.
//


import SwiftUI
import LocalAuthentication
import StoreKit
import Security
import UIKit

// MARK: - Main App Tab Bar
struct MainTabView: View {
    @EnvironmentObject var passwordStore: PasswordStore
    
    @AppStorage("useFaceID") private var useFaceID: Bool = false
    @State private var isAppUnlocked = false
    @State private var showAuthError = false
    @State private var authErrorMessage = ""
    @State private var selectedTab = 0

    var body: some View {
        ZStack {
            if useFaceID && !isAppUnlocked {
                FaceIDLockScreen(
                    onUnlock: { isAppUnlocked = true },
                    onError: { error in
                        authErrorMessage = error
                        showAuthError = true
                    }
                )
                .alert(isPresented: $showAuthError) {
                    Alert(
                        title: Text("Authentication Failed"),
                        message: Text(authErrorMessage),
                        dismissButton: .default(Text("Try Again")) {
                            isAppUnlocked = false
                        }
                    )
                }
            } else {
                TabView(selection: $selectedTab) {
                    GenerateView()
                        .tabItem {
                            Image(systemName: "key.fill")
                            Text("Generate")
                        }
                        .tag(0)
                    
                    PasswordsView()
                        .tabItem {
                            Image(systemName: "lock.doc.fill")
                            Text("Vault")
                        }
                        .tag(1)
                    
                    AuthenticatorView()
                        .tabItem {
                            Image(systemName: "shield.lefthalf.filled")
                            Text("Authenticator")
                        }
                        .tag(2)

                    // --- UPDATED TAB ORDER ---
                    SecurityAuditView()
                        .tabItem {
                            Image(systemName: "network.badge.shield.half.filled")
                            Text("Audit")
                        }
                        .tag(3)

                    SettingsView()
                        .tabItem {
                            Image(systemName: "gearshape.fill")
                            Text("Settings")
                        }
                        .tag(4)
                }
                .accentColor(.accentGold)
                .onChange(of: selectedTab) {
                    FeedbackManager.shared.generateHapticFeedback()
                }
            }
        }
        .onAppear {
            if useFaceID {
                isAppUnlocked = false
            } else {
                isAppUnlocked = true
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            if useFaceID {
                isAppUnlocked = false
            }
        }
    }
}



