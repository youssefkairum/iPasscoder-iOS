//
//  SubscriptionManager.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/21/25.
//

import Foundation
import StoreKit
import OSLog

@MainActor
class SubscriptionManager: ObservableObject {
    
    // MARK - Public Properties

    @Published private(set) var products: [Product] = []
    @Published private(set) var activeTransaction: Transaction?
    @Published private(set) var activeProduct: Product?
    @Published private(set) var isEligibleForTrial = true
    @Published private(set) var status: SubscriptionStatus = .unknown

    // MARK - Private Properties

    private let productIds = ["ipasscoder_premium_monthly", "ipasscoder_premium_yearly"]
    private var transactionUpdates: Task<Void, Never>? = nil
    private let logger = Logger(subsystem: "com.youssefkeram.iPasscoder", category: "SubscriptionManager")

    // MARK - Initialization

    init() {
        transactionUpdates = listenForTransactionUpdates()

        Task(priority: .background) {
            await loadProducts()
            await updateUserSubscriptionStatus()
        }
    }
    
    deinit {
        transactionUpdates?.cancel()
    }

    // MARK - Public Methods

    func purchase(_ product: Product) async throws {
        // The purchase function now only initiates the purchase.
        // The transaction listener is the single source of truth for handling the result.
        _ = try await product.purchase()
    }
    
    func restorePurchases() async -> Bool {
        var restored = false
        do {
            try await AppStore.sync()
            await updateUserSubscriptionStatus()
            
            if status == .subscribed || status == .inTrial {
                restored = true
                logger.info("Purchases successfully restored.")
            } else {
                logger.info("No active subscriptions found to restore.")
            }
        } catch {
            logger.error("Failed to restore purchases: \(error)")
        }
        return restored
    }

    func updateUserSubscriptionStatus() async {
        let oldStatus = self.status
        var validTransaction: Transaction? = nil

        for await verificationResult in Transaction.currentEntitlements {
            if case .verified(let transaction) = verificationResult,
               transaction.revocationDate == nil && (transaction.expirationDate == nil || transaction.expirationDate ?? .distantPast > Date()) {
                 validTransaction = transaction
                 break
            }
        }

        if let finalTransaction = validTransaction {
            if let product = products.first(where: { $0.id == finalTransaction.productID }) {
                activeTransaction = finalTransaction
                activeProduct = product
                status = finalTransaction.offer?.type == .introductory ? .inTrial : .subscribed
                SecurityManager.shared.setPremiumStatus(isPremium: true)

                if status != oldStatus {
                    logger.info("User subscription status changed to '\(self.status)' for product: \(product.displayName)")
                }
            }
        } else {
            status = .notSubscribed
            activeTransaction = nil
            activeProduct = nil
            SecurityManager.shared.setPremiumStatus(isPremium: false)

            if status != oldStatus {
                logger.info("No active subscription found. Status changed to '.notSubscribed'")
            }
        }
        
        await checkTrialEligibility()
    }

    func resetToNonPremium() {
        activeTransaction = nil
        activeProduct = nil
        status = .notSubscribed
        SecurityManager.shared.setPremiumStatus(isPremium: false)
        logger.info("Subscription status has been manually reset to non-premium.")
    }

    // MARK - Private Methods

    private func loadProducts() async {
        do {
            self.products = try await Product.products(for: productIds)
            logger.info("Successfully loaded \(self.products.count) products.")
        } catch {
            logger.error("Failed to fetch products: \(error)")
        }
    }

    private func listenForTransactionUpdates() -> Task<Void, Never> {
        Task(priority: .background) {
            for await verificationResult in Transaction.updates {
                // Regardless of the result, process the state update.
                await self.updateUserSubscriptionStatus()
                
                // Always finish the transaction after processing.
                if case .verified(let transaction) = verificationResult {
                    await transaction.finish()
                } else if case .unverified(let transaction, _) = verificationResult {
                    await transaction.finish()
                }
            }
        }
    }
    
    private func checkTrialEligibility() async {
        var hasHadTrial = false
        for await result in Transaction.all {
            if case .verified(let transaction) = result, transaction.offer?.type == .introductory {
                hasHadTrial = true
                break
            }
        }
        self.isEligibleForTrial = !hasHadTrial
    }
}

// MARK - Supporting Enums

extension SubscriptionManager {
    enum SubscriptionStatus: CustomStringConvertible {
        case unknown
        case notSubscribed
        case inTrial
        case subscribed
        
        var description: String {
            switch self {
            case .unknown: "unknown"
            case .notSubscribed: "notSubscribed"
            case .inTrial: "inTrial"
            case .subscribed: "subscribed"
            }
        }
    }

    enum StoreError: Error, LocalizedError {
        case userCancelled
        case purchasePending
        case unknown

        var errorDescription: String? {
            switch self {
            case .userCancelled:
                return "The purchase was cancelled."
            case .purchasePending:
                return "The purchase is pending approval."
            case .unknown:
                return "An unknown error occurred."
            }
        }
    }
}
