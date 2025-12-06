//
//  SubscriptionView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/21/25.
//

import SwiftUI
import StoreKit

// MARK: - Feature Highlight View
struct FeatureHighlightView: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 20) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentGold)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - Subscription Option View
struct SubscriptionOptionView: View {
    let product: Product
    let isSelected: Bool
    var savings: String? = nil
    let isEligibleForTrial: Bool

    private var isYearly: Bool {
        product.id.contains("yearly")
    }

    private var hasTrial: Bool {
        product.subscription?.introductoryOffer != nil && isEligibleForTrial
    }
    
    // State for the glow animation
    @State private var isGlowing = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(product.displayName)
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.accentGold)
                            .shadow(color: .accentGold, radius: isGlowing ? 8 : 0)
                            .animation(Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isGlowing)
                        
                        Text(product.description)
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text(product.displayPrice)
                            .font(.title3)
                            .fontWeight(.bold)
                        if hasTrial {
                            Text("3-Day Free Trial")
                                .font(.caption2).bold()
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.backgroundGray)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isSelected ? Color.accentGold : Color.subtleGray, lineWidth: 2.5)
            )
            .contentShape(Rectangle())
            .onAppear {
                isGlowing = true
            }
            
            if isYearly, let savings = savings {
                Text("BEST VALUE • \(savings)")
                    .font(.caption2).bold()
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.accentGold)
                    .clipShape(Capsule())
                    .offset(x: -10, y: -10)
            }
        }
    }
}

// MARK: - Purchase Button
struct PurchaseButton: View {
    var hasTrial: Bool
    
    var buttonText: String {
        hasTrial ? "Start Your Free Trial" : "Unlock All Features"
    }

    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(buttonText)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.accentGold)
                .cornerRadius(16)
                .shadow(color: .accentGold.opacity(0.4), radius: 8, y: 4)
        }
    }
}


// MARK: - Main Subscription View
struct SubscriptionView: View {
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @EnvironmentObject var networkMonitor: NetworkMonitor
    @Environment(\.dismiss) var dismiss
    @State private var selectedProductID: String?
    @State private var isPurchasing = false
    @State private var showThankYou = false
    
    // New state for the restore alert
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""

    private var selectedProduct: Product? {
        subscriptionManager.products.first { $0.id == selectedProductID }
    }
    
    // Calculate savings
    private var savingsPercentage: String? {
        guard let monthly = subscriptionManager.products.first(where: { $0.id.contains("monthly") }),
              let yearly = subscriptionManager.products.first(where: { $0.id.contains("yearly") }) else {
            return nil
        }
        
        let monthlyPrice = monthly.price
        let yearlyPrice = yearly.price
        
        let totalMonthlyCost = monthlyPrice * 12
        let savings = totalMonthlyCost - yearlyPrice
        
        // Avoid division by zero
        guard totalMonthlyCost > 0 else { return nil }
        
        let percentage = (savings / totalMonthlyCost) * 100
        
        if percentage > 0 {
            // Correctly round the Decimal
            let percentageDecimal = percentage as NSDecimalNumber
            let roundedPercentage = percentageDecimal.rounding(accordingToBehavior: NSDecimalNumberHandler(roundingMode: .plain, scale: 0, raiseOnExactness: false, raiseOnOverflow: false, raiseOnUnderflow: false, raiseOnDivideByZero: false))
            return "Save \(roundedPercentage.intValue)%!"
        }
        
        return nil
    }

    var body: some View {
        ZStack {
            // Background Gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.backgroundGray, Color.subtleGray.opacity(0.3)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.yellow)
                    Text("Go Premium")
                        .font(.largeTitle.weight(.heavy))
                    Text("Unlock powerful features to secure your digital life.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding()
                .padding(.top, 20)

                // Main content
                ScrollView {
                    VStack(spacing: 24) {
                        // Features List
                        VStack(alignment: .leading, spacing: 20) {
                            FeatureHighlightView(icon: "sparkles", title: "Unlimited Passcodes", subtitle: "Save as many passcodes as you need.")
                            FeatureHighlightView(icon: "arrow.triangle.2.circlepath", title: "Unlimited 2FA", subtitle: "More algorithms and customization.")
                            FeatureHighlightView(icon: "icloud.and.arrow.up.fill", title: "Secure Backup & Sync", subtitle: "Keep your vault safe and synced.")
                        }
                        .padding()
                        
                        // Subscription Options
                        VStack(spacing: 16) {
                            ForEach(subscriptionManager.products) { product in
                                SubscriptionOptionView(product: product, isSelected: selectedProductID == product.id, savings: savingsPercentage, isEligibleForTrial: subscriptionManager.isEligibleForTrial) // Pass the new property
                                    .onTapGesture {
                                        selectedProductID = product.id
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
                
                // Footer
                VStack(spacing: 16) {
                    if !networkMonitor.isConnected {
                        HStack {
                            Image(systemName: "wifi.slash")
                            Text("Offline")
                        }
                        .foregroundColor(.red)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.red.opacity(0.2))
                        .cornerRadius(16)
                    } else if isPurchasing {
                        ProgressView()
                            .frame(height: 50)
                    } else {
                        PurchaseButton(hasTrial: (selectedProduct?.subscription?.introductoryOffer != nil) && subscriptionManager.isEligibleForTrial) {
                            guard let product = selectedProduct else { return }
                            Task {
                                isPurchasing = true
                                await purchase(product)
                                isPurchasing = false
                            }
                        }
                        .disabled(!networkMonitor.isConnected)
                    }

                    Button(action: restorePurchases) {
                        Text("Restore Purchases")
                            .font(.subheadline)
                    }
                    .disabled(!networkMonitor.isConnected)

                    HStack(spacing: 20) {
                        Link("Terms of Use", destination: URL(string: "https://daffy-pig-e2c.notion.site/Terms-of-Use-iPasscoder-276419d040118098a6a9e29ad3e330f9")!)
                        Link("Privacy Policy", destination: URL(string: "https://daffy-pig-e2c.notion.site/Privacy-Policy-iPasscoder-276419d071bf94e71f3fddbc65")!)
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .padding()
            }
            
            // Dismiss Button
            VStack {
                HStack {
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                            .opacity(0.8)
                    }
                    .padding()
                }
                Spacer()
            }
        }
        .onAppear {
            // Pre-select the yearly option as it's the best value
            selectedProductID = subscriptionManager.products.first(where: { $0.id.contains("yearly") })?.id
        }
        .sheet(isPresented: $showThankYou, onDismiss: {
            dismiss()
        }) {
            ThankYouView(isPresented: $showThankYou)
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
        .onChange(of: subscriptionManager.status) { oldStatus, newStatus in
            if newStatus == .subscribed || newStatus == .inTrial {
                showThankYou = true
            } else if newStatus == .notSubscribed {
                dismiss()
            }
        }
    }

    private func purchase(_ product: Product) async {
        do {
            try await subscriptionManager.purchase(product)
        } catch let error as SubscriptionManager.StoreError {
            alertTitle = "Purchase Failed"
            alertMessage = error.localizedDescription
            showAlert = true
        } catch {
            alertTitle = "Purchase Failed"
            alertMessage = "An unknown error occurred."
            showAlert = true
        }
    }

    private func restorePurchases() {
        Task {
            let restored = await subscriptionManager.restorePurchases()
            if restored {
                alertTitle = "Purchases Restored"
                alertMessage = "Your previous purchases have been successfully restored."
            } else {
                alertTitle = "No Purchases Found"
                alertMessage = "We couldn't find any previous purchases to restore."
            }
            showAlert = true
        }
    }
}


// MARK: - New Thank You View
struct ThankYouView: View {
    @Binding var isPresented: Bool
    @State private var animateCheckmark = false
    @State private var showConfetti = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [Color.accentGold.opacity(0.2), Color.backgroundGray]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Confetti
            if showConfetti {
                ForEach(0..<80) { _ in
                    Circle()
                        .fill([Color.accentGold, .yellow, .orange, .white].randomElement()!)
                        .frame(width: .random(in: 5...15), height: .random(in: 5...15))
                        .offset(x: .random(in: -250...250), y: .random(in: -450...450))
                        .opacity(.random(in: 0.3...1.0))
                        .scaleEffect(showConfetti ? 1 : 0)
                        .animation(
                            .spring().delay(.random(in: 0...0.9)),
                            value: showConfetti
                        )
                }
            }

            VStack(spacing: 24) {
                Spacer()

                // Checkmark Icon
                ZStack {
                    Circle()
                        .foregroundColor(Color.accentGold)
                        .frame(width: 120, height: 120)
                        .shadow(color: Color.accentGold.opacity(0.5), radius: 12, y: 6)
                        .scaleEffect(pulse ? 1.05 : 1.0)
                        .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: pulse)


                    Image(systemName: "checkmark")
                        .font(.system(size: 60, weight: .bold))
                        .foregroundColor(.white)
                        .scaleEffect(animateCheckmark ? 1 : 0.5)
                        .opacity(animateCheckmark ? 1 : 0)
                }
                .padding(.bottom, 20)

                // Text Content
                VStack(spacing: 12) {
                    Text("Welcome to Premium!")
                        .font(.largeTitle)
                        .fontWeight(.heavy)
                    
                    Text("Thank you for your support. You've unlocked all premium features!")
                        .font(.headline)
                        .fontWeight(.regular)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                // Unlocked Features List
                VStack(alignment: .leading, spacing: 16) {
                    FeatureHighlightView(icon: "sparkles", title: "Unlimited Passwords", subtitle: "Your vault now has unlimited storage.")
                    FeatureHighlightView(icon: "lock.shield.fill", title: "Unlimited 2FA Accounts", subtitle: "Secure all your online accounts.")
                    FeatureHighlightView(icon: "icloud.and.arrow.up.fill", title: "Encrypted Backups", subtitle: "Export and import your vault securely.")
                }
                .padding()
                .background(Color.backgroundGray.opacity(0.5))
                .cornerRadius(18)
                .padding(.horizontal)


                Spacer()
                Spacer()

                // Done Button
                Button(action: {
                    isPresented = false
                }) {
                    Text("Start Exploring")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentGold)
                        .cornerRadius(16)
                        .shadow(color: .accentGold.opacity(0.4), radius: 8, y: 4)
                }
                .padding()
            }
        }
        .onAppear {
            // Trigger animations and haptic feedback
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            
            withAnimation(.interpolatingSpring(stiffness: 100, damping: 10).delay(0.2)) {
                animateCheckmark = true
            }
            
            withAnimation {
                showConfetti = true
                pulse = true
            }
        }
    }
}




