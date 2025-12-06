//
//  WhatsNewView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/23/25.
//


import SwiftUI

struct WhatsNewView: View {
    var onDismiss: () -> Void

    struct FeatureItemView: View {
        let icon: String
        let title: String
        let subtitle: String

        var body: some View {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(.accentGold)
                    .frame(width: 50)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
            }
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.backgroundGray, Color.subtleGray.opacity(0.3)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                Spacer()

                // Header
                VStack(spacing: 12) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 60, weight: .bold))
                        .foregroundColor(.accentGold)
                    
                    Text("What's New in iPasscoder")
                        .font(.largeTitle)
                        .fontWeight(.heavy)
                        .multilineTextAlignment(.center)

                    Text("Version \(appVersion)")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)

                // Feature List
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // --- NEW FEATURE ADDED ---
                        FeatureItemView(
                            icon: "network.badge.shield.half.filled",
                            title: "Proactive Security Audit",
                            subtitle: "Get a vault security score and automatically check for weak, reused, or even leaked passcodes."
                        )
                        FeatureItemView(
                            icon: "shield.lefthalf.filled",
                            title: "Two-Factor Authentication",
                            subtitle: "Secure your accounts further by adding 2FA codes directly within iPasscoder. Scan QR codes or enter keys manually."
                        )
                        FeatureItemView(
                            icon: "arrow.down.doc.fill",
                            title: "Secure Export & Import",
                            subtitle: "Premium users can now create encrypted backups of their passcodes vault and import them when needed."
                        )
                    }
                    .padding()
                }

                Spacer()

                // Continue Button
                Button(action: onDismiss) {
                    Text("Continue")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentGold)
                        .cornerRadius(16)
                        .shadow(color: Color.accentGold.opacity(0.4), radius: 8, y: 4)
                }
                .padding()
            }
        }
    }
    
    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "N/A"
    }
}
