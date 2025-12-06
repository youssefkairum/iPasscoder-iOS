

//
//  StatusOverlayView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/24/25.
//

import SwiftUI

struct StatusOverlayView: View {
    enum Status {
        case inProgress(String)
        case success(String)
        case failure(String)
    }

    @Binding var status: Status
    var onDismiss: () -> Void

    var body: some View {
        ZStack {
            // Blurred background
            Color.black.opacity(0.4)
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 20) {
                switch status {
                case .inProgress(let message):
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                    Text(message)
                        .font(.headline)
                        .foregroundColor(.white)
                case .success(let message):
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.green)
                    Text(message)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    Button("Done", action: onDismiss)
                        .buttonStyle(.borderedProminent)
                        .tint(.accentGold)
                case .failure(let message):
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.red)
                    Text(message)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    Button("Try Again", action: onDismiss)
                        .buttonStyle(.bordered)
                }
            }
            .padding(40)
            .background(.thinMaterial)
            .cornerRadius(25)
            .shadow(radius: 10)
        }
    }
}
