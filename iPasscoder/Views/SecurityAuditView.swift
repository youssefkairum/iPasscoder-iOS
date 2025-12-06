//
//  SecurityAuditView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/26/25.
//

import SwiftUI

struct SecurityAuditView: View {
    @EnvironmentObject var passwordStore: PasswordStore
    @State private var auditResults: [AuditedPassword] = []
    @State private var isScanning = false
    
    @State private var showScanError = false
    @State private var scanErrorMessage = ""

    // Computed properties for the dashboard
    private var securityScore: Int {
        guard !passwordStore.savedPasswords.isEmpty else { return 100 }
        let totalPasswords = passwordStore.savedPasswords.count
        let issues = auditResults.count
        let score = 100 - Int((Double(issues) / Double(totalPasswords)) * 100)
        return max(0, score)
    }

    private var scoreColor: Color {
        switch securityScore {
        case 90...100: .green
        case 70..<90: .yellow
        default: .red
        }
    }
    
    // Group results by warning type
    private func results(for warning: SecurityWarning) -> [AuditedPassword] {
        auditResults.filter { $0.warnings.contains(warning) }
    }

    var body: some View {
        NavigationView {
            Group {
                // --- NEW: Check for an empty vault first ---
                if passwordStore.savedPasswords.isEmpty {
                    EmptyAuditView()
                } else if isScanning {
                    VStack {
                        ProgressView("Scanning your vault...")
                            .progressViewStyle(CircularProgressViewStyle(tint: .accentGold))
                            .scaleEffect(1.5)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 24) {
                            SecurityScoreView(score: securityScore, color: scoreColor)
                            
                            if !results(for: .leakedPassword).isEmpty {
                                AuditSectionView(warningType: .leakedPassword, results: results(for: .leakedPassword))
                            }
                            if !results(for: .reusedPassword).isEmpty {
                                AuditSectionView(warningType: .reusedPassword, results: results(for: .reusedPassword))
                            }
                            if !results(for: .weakPassword).isEmpty {
                                AuditSectionView(warningType: .weakPassword, results: results(for: .weakPassword))
                            }
                            if !results(for: .oldPassword).isEmpty {
                                AuditSectionView(warningType: .oldPassword, results: results(for: .oldPassword))
                            }
                            
                            if auditResults.isEmpty {
                                Text("✅\nNo security risks found.")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding()
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Security Audit")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: runScan) {
                        Image(systemName: "arrow.clockwise.circle")
                            .font(.title2)
                    }
                    .disabled(isScanning || passwordStore.savedPasswords.isEmpty) // Disable if scanning or vault is empty
                }
            }
            .onAppear {
                if !passwordStore.savedPasswords.isEmpty && auditResults.isEmpty {
                    runScan()
                }
            }
            .alert("Scan Failed", isPresented: $showScanError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(scanErrorMessage)
            }
        }
    }
    
    private func runScan() {
        Task {
            isScanning = true
            do {
                auditResults = try await passwordStore.runSecurityAudit()
            } catch {
                scanErrorMessage = "Failed to check for leaked passcodes. Please check your internet connection and try again. \n\n(\(error.localizedDescription))"
                showScanError = true
            }
            isScanning = false
        }
    }
}


// MARK: - Helper UI Components

// --- NEW: A dedicated view for the empty state ---
struct EmptyAuditView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "network.badge.shield.half.filled")
                .font(.system(size: 80))
                .foregroundColor(.secondary)
            Text("Your Vault is Empty")
                .font(.largeTitle.bold())
            Text("Add passcodes to your vault to see your security score and check for risks.")
                .font(.headline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}


struct SecurityScoreView: View {
    // ... (This view is unchanged) ...
    let score: Int
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Text("Vault Security Score")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("\(score)%")
                .font(.system(size: 72, weight: .bold, design: .rounded))
                .foregroundColor(color)
            
            Text(scoreText(for: score))
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
    }
    
    private func scoreText(for score: Int) -> String {
        switch score {
        case 90...100: "Excellent! Your vault is in great shape."
        case 70..<90: "Good, but there's room for improvement."
        default: "Action recommended. Please review the warnings below."
        }
    }
}

struct AuditSectionView: View {
    // ... (This view is unchanged) ...
    let warningType: SecurityWarning
    let results: [AuditedPassword]
    @State private var isExpanded = true

    var body: some View {
        VStack(spacing: 0) {
            Button(action: { withAnimation { isExpanded.toggle() } }) {
                HStack {
                    Image(systemName: warningIcon(for: warningType))
                        .foregroundColor(warningColor(for: warningType))
                    Text(warningType.rawValue)
                        .font(.headline.bold())
                    Text("(\(results.count))")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                }
                .padding()
                .background(Color.backgroundGray)
            }
            .buttonStyle(.plain)

            if isExpanded {
                ForEach(results) { result in
                    VStack(spacing: 0) {
                        Divider().padding(.leading, 58)
                        AuditResultDetailRow(result: result)
                    }
                }
            }
        }
        .background(Color.backgroundGray)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.subtleGray, lineWidth: 1)
        )
    }
    
    private func warningIcon(for warning: SecurityWarning) -> String {
        switch warning {
        case .weakPassword: "exclamationmark.triangle.fill"
        case .reusedPassword: "doc.on.doc.fill"
        case .oldPassword: "calendar.badge.exclamationmark"
        case .leakedPassword: "person.badge.key.fill"
        }
    }

    private func warningColor(for warning: SecurityWarning) -> Color {
        switch warning {
        case .weakPassword, .leakedPassword, .reusedPassword: .red
        case .oldPassword: .orange
        }
    }
}

struct AuditResultDetailRow: View {
    // ... (This view is unchanged) ...
    let result: AuditedPassword
    
    var body: some View {
        HStack(spacing: 12) {
            LogoView(issuer: result.name)
                .padding(.leading)
            
            Text(result.name)
                .font(.system(.body))
            
            Spacer()
        }
        .frame(height: 55)
    }
}
