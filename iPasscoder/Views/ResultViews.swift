//
//  ResultViews.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/24/25.
//

import SwiftUI

// MARK: - Export Result View (Improved UI)
struct ExportResultView: View {
    let result: Result<URL, Error>
    var onDismiss: () -> Void
    var onShare: (URL) -> Void
    
    @Environment(\.presentationMode) var presentationMode
    @State private var pulseAnimation = false

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [Color.backgroundGray, Color.subtleGray.opacity(0.3)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                // Main content based on result
                VStack(spacing: 16) {
                    switch result {
                    case .success:
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.green)
                            .scaleEffect(pulseAnimation ? 1.1 : 1.0)
                        
                        Text("Backup Ready")
                            .font(.largeTitle.weight(.heavy))
                        
                        Text("Your encrypted vault is ready to be saved or shared.")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                    case .failure(let error):
                        Image(systemName: "xmark.shield.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.red)

                        Text("Export Failed")
                            .font(.largeTitle.weight(.heavy))

                        Text(error.localizedDescription)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding()
                            .background(Color.black.opacity(0.1))
                            .cornerRadius(12)
                            .padding(.horizontal)
                    }
                }
                
                Spacer()
                
                // Action Buttons
                VStack(spacing: 16) {
                    if case .success(let url) = result {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                onShare(url)
                            }
                        }) {
                            Text("Share Backup")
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
                    
                    Button(action: onDismiss) {
                        Text(result.isSuccess ? "Done" : "Close")
                            .font(.headline)
                    }
                }
                .padding()
            }
        }
        .onAppear {
            if result.isSuccess {
                FeedbackManager.shared.generateNotificationHaptic(type: .success)
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    pulseAnimation = true
                }
            } else {
                FeedbackManager.shared.generateNotificationHaptic(type: .error)
            }
        }
    }
}


// MARK: - Import Result View (Improved UI)
struct ImportResultView: View {
    let result: Result<Int, Error>
    var onDismiss: () -> Void
    @State private var showConfetti = false

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [Color.backgroundGray, Color.accentGold.opacity(0.2)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Confetti animation on success
            if showConfetti {
                ForEach(0..<80) { _ in
                    Circle()
                        .fill([Color.accentGold, .yellow, .orange, .white].randomElement()!)
                        .frame(width: .random(in: 5...15), height: .random(in: 5...15))
                        .offset(x: .random(in: -250...250), y: .random(in: -450...450))
                        .opacity(.random(in: 0.3...1.0))
                        .scaleEffect(showConfetti ? 1 : 0)
                        .animation(.spring().delay(.random(in: 0...0.5)), value: showConfetti)
                }
            }

            VStack(spacing: 24) {
                Spacer()

                // Main content based on result
                VStack(spacing: 16) {
                    switch result {
                    case .success(let count):
                        Image(systemName: "sparkles")
                            .font(.system(size: 80))
                            .foregroundColor(.accentGold)
                        
                        Text("Import Complete")
                            .font(.largeTitle.weight(.heavy))
                        
                        Text(count > 0 ? "**\(count)** new passcodes(s) have been securely added to your vault." : "Your vault is already up to date.")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                    case .failure(let error):
                        Image(systemName: "xmark.shield.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.red)

                        Text("Import Failed")
                            .font(.largeTitle.weight(.heavy))

                        Text(error.localizedDescription)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding()
                            .background(Color.black.opacity(0.1))
                            .cornerRadius(12)
                            .padding(.horizontal)
                    }
                }
                
                Spacer()
                
                // Action Button
                Button(action: onDismiss) {
                    Text("Return to Settings")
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
            if case .success(let count) = result, count > 0 {
                FeedbackManager.shared.generateNotificationHaptic(type: .success)
                showConfetti = true
            } else if result.isSuccess {
                // No haptic if no new passwords were added
            } else {
                FeedbackManager.shared.generateNotificationHaptic(type: .error)
            }
        }
    }
}

// Helper to check the result type easily
extension Result {
    var isSuccess: Bool {
        if case .success = self { return true }
        return false
    }
}
