//
//  SplashScreenView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 5/30/25.
//

import SwiftUI

struct SplashScreenView: View {
    @State private var animate = false
    @Binding var isActive: Bool

    var body: some View {
        VStack {
            Spacer()
            // Use the bundle app icon
            AppBundleIcon()
                .frame(width: 130, height: 130)
                .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                .shadow(radius: 8)
                .scaleEffect(animate ? 1.0 : 0.8)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 0.8), value: animate)
                .onAppear {
                    animate = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        withAnimation {
                            self.isActive = false
                        }
                    }
                }
                .padding(.bottom, 20)

            Text("iPasscoder")
                .font(.largeTitle)
                .fontWeight(.bold)
                .opacity(animate ? 1 : 0)
                .offset(y: animate ? 0 : 20)
                .animation(.easeOut(duration: 0.8).delay(0.2), value: animate)

            Spacer()
            Text("© 2025 Youssef Keram. All rights reserved.")
                .font(.footnote)
                .foregroundColor(.secondary)
                .padding(.bottom, 28)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 0.8).delay(0.3), value: animate)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

import SwiftUI

struct AppBundleIcon: View {
    var body: some View {
        if let uiImage = Self.bundleIcon() {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFit()
        } else {
            // Fallback in case the icon can't be loaded
            Color.gray
        }
    }
    
    static func bundleIcon() -> UIImage? {
        guard
            let iconsDictionary = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any],
            let primaryIconsDictionary = iconsDictionary["CFBundlePrimaryIcon"] as? [String: Any],
            let iconFiles = primaryIconsDictionary["CFBundleIconFiles"] as? [String],
            let lastIcon = iconFiles.last
        else {
            return nil
        }
        return UIImage(named: lastIcon)
    }
}

