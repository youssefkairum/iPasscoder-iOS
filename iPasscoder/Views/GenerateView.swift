// iPasscoder Trial/iPasscoder/Views/GenerateView.swift
//
//  GenerateView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 5/30/25.
//
import SwiftUI
import AVFoundation
import UIKit

// MARK: - Password Generator Tab (was ContentView, now GenerateView)
struct GenerateView: View {
    @EnvironmentObject var passwordStore: PasswordStore

    // Options State
    @State private var includeSymbols = true
    @State private var includeUppercase = false
    @State private var charCount = 10

    // Output State
    @State private var password = ""
    @State private var showCopiedAlert = false
    @State private var showSaveSheet = false
    @State private var showSubscriptionSheet = false
    @State private var passwordName = ""
    @State private var showSaveErrorAlert = false
    @Namespace private var animatePassword

    var body: some View {
        NavigationView {
            ZStack {
                VStack(alignment: .leading, spacing: 20) {
                    TitleHeader()
                        .padding(.top, 12)

                    OptionsSection(
                        includeSymbols: $includeSymbols,
                        includeUppercase: $includeUppercase,
                        charCount: $charCount,
                        onGenerate: {
                            if passwordStore.savedPasswords.count >= 5 && !SecurityManager.shared.isPremium() {
                                showSubscriptionSheet = true
                            } else {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                                    generatePassword()
                                }
                            }
                        }
                    )
                    
                    PasswordSection(
                        password: password,
                        strength: PasswordStrengthEvaluator.evaluate(password: password),
                        onCopy: {
                            withAnimation(.easeInOut(duration: 0.2)) { copyToClipboard() }
                        },
                        onSave: {
                            if !password.isEmpty {
                                if passwordStore.savedPasswords.count >= 5 && !SecurityManager.shared.isPremium() {
                                    showSubscriptionSheet = true
                                } else {
                                    passwordName = ""
                                    showSaveSheet = true
                                }
                            }
                        }
                    )
                    .matchedGeometryEffect(id: "passwordBar", in: animatePassword)

                    Spacer()
                    HStack {
                        Spacer()
                        Image(systemName: "key.2.on.ring.fill")
                            .font(.system(size: 120, weight: .thin))
                            .foregroundColor(.accentGold)
                        Spacer()
                    }
                    .padding(.bottom, 60)

                }
                .padding(.horizontal)
            }
            .alert(isPresented: $showCopiedAlert) {
                Alert(
                    title: Text("Passcode Copied"),
                    message: Text("Passcode has been copied to the clipboard."),
                    dismissButton: .default(Text("OK"))
                )
            }
            .sheet(isPresented: $showSubscriptionSheet) {
                SubscriptionView()
            }
            .alert("Save Passcode", isPresented: $showSaveSheet, actions: {
                TextField("Name for this passcode", text: $passwordName)
                Button("Save", action: {
                    withAnimation(.spring()) {
                        if !passwordStore.add(name: passwordName, value: password) {
                            showSaveErrorAlert = true
                        }
                    }
                    showSaveSheet = false
                    passwordName = ""
                }).disabled(passwordName.trimmingCharacters(in: .whitespaces).isEmpty)
                Button("Cancel", role: .cancel) {
                    showSaveSheet = false
                    passwordName = ""
                }
            }, message: {
                Text(password)
            })
            .alert("Entry Exists", isPresented: $showSaveErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("A passcode with this name or value already exists in your vault.")
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    func generatePassword() {
        let generator = PasswordGenerator(
            includeSymbols: includeSymbols,
            includeUppercase: includeUppercase,
            length: charCount
        )
        password = generator.generate()
        
        FeedbackManager.shared.generateHapticFeedback()
        FeedbackManager.shared.playSound()
    }

    func copyToClipboard() {
        guard !password.isEmpty else { return }
        #if os(iOS)
        UIPasteboard.general.string = password
        #endif
        showCopiedAlert = true
    }
}


// MARK: - UI and Logic Helper Components
struct TitleHeader: View {
    var body: some View {
        Text("iPasscoder")
            .font(.largeTitle)
            .bold()
            .padding(.top)
    }
}

struct OptionsSection: View {
    @Binding var includeSymbols: Bool
    @Binding var includeUppercase: Bool
    @Binding var charCount: Int
    var onGenerate: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("OPTIONS")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.leading, 10)
                .padding(.bottom, 2)

            VStack(spacing: 0) {
                ToggleRow(title: "Symbols", description: "e.g. @#$%", isOn: $includeSymbols)
                Divider()
                ToggleRow(title: "Uppercase", description: "e.g. ABC", isOn: $includeUppercase)
                Divider()
                CharacterCountRow(count: $charCount)
            }
            .padding(.vertical, 10)
            .background(Color.backgroundGray)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.subtleGray, lineWidth: 1)
            )

            Button(action: onGenerate) {
                Text("Generate Passcode")
                    .frame(maxWidth: .infinity)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.accentGold)
                    .cornerRadius(16)
            }
            .padding(.top)
        }
        .padding(.horizontal, 4)
    }
}

struct PasswordSection: View {
    let password: String
    let strength: PasswordStrength
    let onCopy: () -> Void
    let onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("PASSCODE")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.leading, 10)
                .padding(.bottom, 2)

            HStack {
                Text(password.isEmpty ? "Your new passcode" : password)
                    .font(.system(size: 22, weight: .medium, design: .monospaced))
                    .foregroundColor(password.isEmpty ? .secondary : .primary)
                    .padding(.leading, 16)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .id("password" + password)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.8)), removal: .opacity))

                Spacer()
                if !password.isEmpty {
                    Group {
                        StrengthIndicator(strength: strength)
                        SaveButton(onSave: onSave)
                    }
                    .transition(.opacity.combined(with: .scale))
                }
            }
            .frame(height: 60)
            .background(Color.backgroundGray)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.subtleGray, lineWidth: 1)
            )
            .contentShape(Rectangle())
            .onTapGesture {
                if !password.isEmpty {
                    onCopy()
                }
            }
        }
        .padding(.horizontal, 4)
    }
}

struct StrengthIndicator: View {
    let strength: PasswordStrength

    var body: some View {
        HStack {
            StrengthBar(
                strength: strength,
                width: 44, height: 8
            )
            .padding(.trailing, 2)
            Image(systemName: "lock.fill")
                .foregroundColor(strength.color)
                .padding(.trailing, 10)
        }
    }
}

struct SaveButton: View {
    let onSave: () -> Void

    var body: some View {
        Button(action: onSave) {
            Image(systemName: "plus.circle")
                .foregroundColor(.accentGold)
                .font(.title2)
        }
        .padding(.trailing, 6)
    }
}


struct ToggleRow: View {
    let title: String
    let description: String
    @Binding var isOn: Bool
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(title)
                    .font(.system(size: 17))
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(Color.accentGold)
        }
        .padding(.horizontal, 16)
        .frame(height: 50)
    }
}

struct CharacterCountRow: View {
    @Binding var count: Int
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Length: \(count)")
                    .font(.system(size: 17))
                Text("e.g. 12")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Stepper("", value: $count, in: 4...32)
                .labelsHidden()
                .tint(Color.accentGold)
        }
        .padding(.horizontal, 16)
        .frame(height: 50)
    }
}

