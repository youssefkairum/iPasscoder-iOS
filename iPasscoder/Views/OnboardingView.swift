//
//  OnboardingView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/23/25.
//


import SwiftUI

struct OnboardingPageView: View {
    let icon: String
    let title: String
    let description: String
    @State private var isAnimating: Bool = false

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 100, weight: .bold))
                .foregroundColor(.accentGold)
                .shadow(color: Color.accentGold.opacity(0.3), radius: 10, y: 5)
                .scaleEffect(isAnimating ? 1 : 0.8)
                .opacity(isAnimating ? 1 : 0)
            
            Text(title)
                .font(.largeTitle)
                .fontWeight(.heavy)
                .multilineTextAlignment(.center)
                .scaleEffect(isAnimating ? 1 : 0.9)
                .opacity(isAnimating ? 1 : 0)
                .animation(.easeOut(duration: 0.5).delay(0.2), value: isAnimating)

            Text(description)
                .font(.headline)
                .fontWeight(.regular)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal, 20)
                .opacity(isAnimating ? 1 : 0)
                .animation(.easeOut(duration: 0.5).delay(0.4), value: isAnimating)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                isAnimating = true
            }
        }
    }
}

struct PageIndicator: View {
    let numberOfPages: Int
    @Binding var currentPage: Int

    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<numberOfPages, id: \.self) { index in
                Capsule()
                    .fill(currentPage == index ? Color.accentGold : Color.subtleGray)
                    .frame(width: currentPage == index ? 30 : 10, height: 10)
                    .animation(.spring(), value: currentPage)
            }
        }
    }
}

struct OnboardingView: View {
    var onGetStarted: () -> Void
    @State private var currentPage = 0

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.backgroundGray, Color.subtleGray.opacity(0.3)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack {
                // Header
                HStack {
                    Spacer()
                    AppBundleIcon()
                        .frame(width: 40, height: 40)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    Text("iPasscoder")
                        .font(.title3)
                        .fontWeight(.bold)
                    Spacer()
                }
                .padding(.top, 20)
                
                Spacer()

                // TabView for pages
                TabView(selection: $currentPage) {
                    OnboardingPageView(
                        icon: "key.horizontal.fill",
                        title: "Ultimate Passcode Security",
                        description: "Generate and store unbreakable passcodes for all your accounts in a secure, encrypted vault."
                    )
                    .tag(0)

                    OnboardingPageView(
                        icon: "shield.lefthalf.filled",
                        title: "Two-Factor Authentication",
                        description: "Add a powerful layer of security by managing your 2FA codes directly within the app."
                    )
                    .tag(1)
                    
                    // --- NEW ONBOARDING PAGE ---
                    OnboardingPageView(
                        icon: "network.badge.shield.half.filled",
                        title: "Proactive Security Audits",
                        description: "Automatically scan your vault for weak, reused, or even leaked passcodes to stay ahead of threats."
                    )
                    .tag(2)

                    OnboardingPageView(
                        icon: "faceid",
                        title: "Biometric Protection",
                        description: "Access your vault instantly and securely with the power of Face ID or Touch ID."
                    )
                    .tag(3) // <-- Updated tag
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                Spacer()

                // Page Indicator
                PageIndicator(numberOfPages: 4, currentPage: $currentPage) // <-- Updated page count
                    .padding(.bottom, 30)

                // Continue Button
                if currentPage == 3 { // <-- Updated condition
                    Button(action: onGetStarted) {
                        Text("Get Started")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentGold)
                            .cornerRadius(16)
                            .shadow(color: Color.accentGold.opacity(0.4), radius: 8, y: 4)
                    }
                    .padding(.horizontal)
                    .transition(.opacity.combined(with: .scale))
                } else {
                    // Placeholder for button to maintain layout consistency
                     Button(action: {}) {
                        Text("Get Started")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentGold)
                            .cornerRadius(16)
                    }
                    .padding(.horizontal)
                    .opacity(0)
                    .disabled(true)
                }
            }
            .animation(.easeInOut, value: currentPage)
            .padding(.bottom, 40)
        }
    }
}

