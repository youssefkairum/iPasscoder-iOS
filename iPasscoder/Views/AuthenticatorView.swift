//
//  AuthenticatorView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/23/25.
//

import SwiftUI

struct AuthenticatorView: View {
    @EnvironmentObject var passwordStore: PasswordStore
    @State private var isShowingScanner = false
    @State private var isShowingManualEntry = false
    @State private var showSubscriptionSheet = false

    var body: some View {
        NavigationView {
            VStack {
                if passwordStore.twoFactorAccounts.isEmpty {
                    // --- UPDATED: Using the consistent EmptyStateView ---
                    EmptyStateView(
                        iconName: "shield.lefthalf.filled",
                        title: "No 2FA Accounts",
                        description: "Tap the '+' button above to add your first account."
                    )
                } else {
                    List {
                        ForEach(passwordStore.sortedTwoFactorAccounts) { account in
                            TwoFactorAuthRowView(account: account)
                                .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Authenticator")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {
                            if passwordStore.twoFactorAccounts.count >= 1 && !SecurityManager.shared.isPremium() {
                                showSubscriptionSheet = true
                            } else {
                                isShowingScanner = true
                            }
                        }) {
                            Label("Scan QR Code", systemImage: "qrcode.viewfinder")
                        }
                        Button(action: {
                            if passwordStore.twoFactorAccounts.count >= 1 && !SecurityManager.shared.isPremium() {
                                showSubscriptionSheet = true
                            } else {
                                isShowingManualEntry = true
                            }
                        }) {
                            Label("Enter Key Manually", systemImage: "keyboard")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $isShowingScanner) {
                QRCodeScannerView { code in
                    if let account = OTPURLParser.parse(from: code) {
                        passwordStore.add(twoFactorAccount: account)
                    }
                    isShowingScanner = false
                }
            }
            .sheet(isPresented: $isShowingManualEntry) {
                AddAuthenticatorManualView()
            }
            .sheet(isPresented: $showSubscriptionSheet) {
                SubscriptionView()
            }
        }
    }
}
