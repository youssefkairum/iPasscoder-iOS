//
//  TwoFactorAuthRowView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/23/25.
//

import SwiftUI

struct TwoFactorAuthRowView: View {
    let account: PasswordStore.TwoFactorAuthAccount
    @State private var totpCode: String = ""
    @State private var countdown: Double = 0.0
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    // Add a reference to the PasswordStore
    @EnvironmentObject var passwordStore: PasswordStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text(account.issuer)
                        .font(.headline).bold()
                    Text(account.accountName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
                CircularCountdownView(countdown: $countdown)
                    .frame(width: 30, height: 30)
            }
            Text(totpCode)
                .font(.system(size: 32, weight: .bold, design: .monospaced))
                .foregroundColor(.accentGold)
                .onTapGesture {
                    copyToClipboard()
                }
        }
        .padding()
        .background(Color.backgroundGray)
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.subtleGray, lineWidth: 1)
        )
        .onAppear(perform: updateCode)
        .onReceive(timer) { _ in
            updateCode()
        }
        .contextMenu {
            Button(action: {
                copyToClipboard()
            }) {
                Label("Copy Code", systemImage: "doc.on.doc")
            }
            
            Button(role: .destructive, action: {
                passwordStore.remove(twoFactorAccount: account)
            }) {
                Label("Delete Account", systemImage: "trash")
            }
        }
    }

    private func updateCode() {
        let period: TimeInterval = 30
        // --- IMPROVEMENT: Use the account's specific algorithm and digits ---
        let generator = TOTPGenerator(
            secret: base32DecodeToData(account.secretKey) ?? Data(),
            digits: account.digits,
            period: period,
            algorithm: account.algorithm
        )
        
        let now = Date()
        self.totpCode = generator.generate(at: now) ?? String(repeating: "-", count: account.digits) // Adjust placeholder
        
        let timePassed = now.timeIntervalSince1970.truncatingRemainder(dividingBy: period)
        self.countdown = 1.0 - (timePassed / period)
    }

    private func copyToClipboard() {
        UIPasteboard.general.string = totpCode
    }
}

struct CircularCountdownView: View {
    @Binding var countdown: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(lineWidth: 4)
                .opacity(0.3)
                .foregroundColor(.gray)

            Circle()
                .trim(from: 0.0, to: CGFloat(min(self.countdown, 1.0)))
                .stroke(style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                .foregroundColor(.accentGold)
                .rotationEffect(Angle(degrees: 270.0))
                .animation(.linear(duration: 1.0), value: countdown)
        }
    }
}
