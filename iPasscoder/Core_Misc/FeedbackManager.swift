//
//  FeedbackManager.swift
//  iPasscoder
//
//  Created by Youssef Keram on 5/30/25.
//

import SwiftUI
import AVFoundation
import UIKit

// MARK: - Feedback Manager for Haptics and Sounds
class FeedbackManager {
    static let shared = FeedbackManager()

    private init() {}

    func playSound() {
        AudioServicesPlaySystemSound(1103) // Plays a "tink" sound
    }

    func generateHapticFeedback(style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    // CORRECTED: New function for notification-style haptics
    func generateNotificationHaptic(type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
}
