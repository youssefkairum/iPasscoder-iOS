//
//  iPasscoderApp.swift
//  iPasscoder
//
//  Created by Youssef Keram on 5/30/25.
//


import SwiftUI
import UIKit

@main
struct iPasscoderApp: App {
    @StateObject private var passwordStore = PasswordStore()
    @StateObject private var subscriptionManager = SubscriptionManager()
    @StateObject private var networkMonitor = NetworkMonitor()
    @State private var showSplash = true
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    
    @AppStorage("lastLaunchedVersion") private var lastLaunchedVersion: String = ""
    @State private var showWhatsNew = false
    @State private var showOnboarding = false
    
    // Security states
    @State private var showSecurityWarning = false
    @State private var isSecurityCheckComplete = false // New state to control the app flow
    
    @Environment(\.scenePhase) var scenePhase

    var body: some Scene {
        WindowGroup {
            Group {
                if isSecurityCheckComplete {
                    ZStack {
                        // Main content is always present but revealed after splash
                        MainTabView()
                            .environmentObject(passwordStore)
                            .environmentObject(subscriptionManager)
                            .environmentObject(networkMonitor)
                            .preferredColorScheme(isDarkMode ? .dark : .light)
                            .opacity(showSplash ? 0 : 1) // Fade in main view

                        if showSplash {
                            SplashScreenView(isActive: $showSplash)
                                .transition(.opacity) // Fade out splash view
                                .zIndex(1) // Ensure splash is on top
                        }
                    }
                    .onChange(of: showSplash) {
                        if !showSplash {
                            // This now runs *after* the splash screen is dismissed.
                            checkForUpdate()
                            if !hasCompletedOnboarding {
                                showOnboarding = true
                            }
                        }
                    }
                    .onAppear {
                        NotificationManager.shared.requestAuthorization()
                    }
                    .onChange(of: scenePhase) { oldPhase, newPhase in
                        if newPhase == .active {
                            Task {
                                await subscriptionManager.updateUserSubscriptionStatus()
                            }
                        }
                        
                        if newPhase == .background {
                            NotificationManager.shared.scheduleReminders()
                        }
                    }
                    .fullScreenCover(isPresented: $showOnboarding) {
                        OnboardingView {
                            hasCompletedOnboarding = true
                            showOnboarding = false
                        }
                    }
                    .sheet(isPresented: $showWhatsNew) {
                        WhatsNewView {
                            showWhatsNew = false
                        }
                    }
                } else {
                    Color.clear // Blank view during security check
                }
            }
            .onAppear {
                if !isSecurityCheckComplete {
                    if !SecurityManager.shared.isDeviceSecure() {
                        showSecurityWarning = true
                    } else {
                        isSecurityCheckComplete = true
                    }
                }
            }
            .alert("Security Warning", isPresented: $showSecurityWarning) {
                Button("OK", role: .cancel) {
                    isSecurityCheckComplete = true
                }
            } message: {
                Text("This device appears to be Jailbroken. For your security, some features may be limited.")
            }
        }
    }
    
    private func checkForUpdate() {
        let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        
        if hasCompletedOnboarding && currentVersion != lastLaunchedVersion {
            showWhatsNew = true
            lastLaunchedVersion = currentVersion
        } else if !hasCompletedOnboarding {
            lastLaunchedVersion = currentVersion
        }
    }
}










