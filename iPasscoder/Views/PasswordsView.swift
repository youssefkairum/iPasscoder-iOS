// iPasscoder/Views/PasswordsView.swift
//
//  PasswordsView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 5/30/25.
//

import SwiftUI
import LocalAuthentication

// --- A reusable view for empty states ---
struct EmptyStateView: View {
    let iconName: String
    let title: String
    let description: String

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: iconName)
                .font(.system(size: 80))
                .foregroundColor(.secondary)
            Text(title)
                .font(.largeTitle.bold())
            Text(description)
                .font(.headline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Spacer()
            Spacer()
        }
        .padding()
    }
}

// MARK: - UI Improvement: Logo View (Expanded Icon List)
struct LogoView: View {
    let issuer: String
    
    var body: some View {
        Image(systemName: iconName(for: issuer))
            .font(.title2)
            .frame(width: 40, height: 40)
            .background(Color.subtleGray)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
    
    private func iconName(for issuer: String) -> String {
        let lowercasedIssuer = issuer.lowercased()
        
        if lowercasedIssuer.contains("google") { return "g.circle.fill" }
        if lowercasedIssuer.contains("apple") { return "apple.logo" }
        if lowercasedIssuer.contains("facebook") { return "f.cursive.circle.fill" }
        if lowercasedIssuer.contains("instagram") { return "camera.macro" }
        if lowercasedIssuer.contains("twitter") || lowercasedIssuer.contains(" x ") { return "x.squareroot" }
        if lowercasedIssuer.contains("linkedin") { return "person.crop.square.fill" }
        if lowercasedIssuer.contains("snapchat") { return "camera.metering.spot" }
        if lowercasedIssuer.contains("tiktok") { return "music.note" }
        if lowercasedIssuer.contains("reddit") { return "dot.radiowaves.left.and.right" }
        if lowercasedIssuer.contains("pinterest") { return "pin.fill" }
        if lowercasedIssuer.contains("whatsapp") { return "phone.bubble.left.fill" }
        if lowercasedIssuer.contains("telegram") { return "paperplane.fill" }
        
        if lowercasedIssuer.contains("microsoft") || lowercasedIssuer.contains("outlook") || lowercasedIssuer.contains("office") { return "icloud.fill" }
        if lowercasedIssuer.contains("github") { return "ant.circle.fill" }
        if lowercasedIssuer.contains("dropbox") { return "shippingbox.fill" }
        if lowercasedIssuer.contains("slack") { return "bubble.left.and.bubble.right.fill" }
        if lowercasedIssuer.contains("trello") { return "square.and.pencil" }
        if lowercasedIssuer.contains("zoom") { return "video.fill" }
        if lowercasedIssuer.contains("adobe") { return "a.square.fill" }
        if lowercasedIssuer.contains("notion") { return "doc.text.fill" }
        
        if lowercasedIssuer.contains("amazon") { return "cart.fill" }
        if lowercasedIssuer.contains("paypal") { return "dollarsign.circle.fill" }
        if lowercasedIssuer.contains("bank") { return "building.columns.fill" }
        if lowercasedIssuer.contains("credit card") || lowercasedIssuer.contains("visa") || lowercasedIssuer.contains("mastercard") { return "creditcard.fill" }
        if lowercasedIssuer.contains("ebay") { return "tag.fill" }
        if lowercasedIssuer.contains("shopify") { return "bag.fill" }
        
        if lowercasedIssuer.contains("netflix") { return "film.fill" }
        if lowercasedIssuer.contains("spotify") { return "music.mic" }
        if lowercasedIssuer.contains("youtube") { return "play.tv.fill" }
        if lowercasedIssuer.contains("steam") { return "gamecontroller.fill" }
        if lowercasedIssuer.contains("twitch") { return "play.display" }
        if lowercasedIssuer.contains("discord") { return "ellipsis.bubble.fill" }
        if lowercasedIssuer.contains("playstation") { return "gamecontroller.fill" }
        if lowercasedIssuer.contains("xbox") { return "gamecontroller.fill" }

        return "key.fill"
    }
}
// MARK: - Corrected Password List Row
struct PasswordRowView: View {
    @EnvironmentObject var passwordStore: PasswordStore
    let password: PasswordStore.SavedPassword
    @State private var showCopiedMessage = false

    var body: some View {
        HStack(spacing: 12) {
            LogoView(issuer: password.name)

            VStack(alignment: .leading, spacing: 6) {
                Text(password.name)
                    .font(.headline)
                    .fontWeight(.bold)
                
                Button(action: copyToClipboard) {
                    HStack {
                        Text(password.value)
                            .font(.system(.body, design: .monospaced))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Image(systemName: "doc.on.doc")
                            .font(.caption)
                    }
                }
                .buttonStyle(.plain)
            }

            Spacer()

            if showCopiedMessage {
                Text("Copied!")
                    .font(.caption)
                    .foregroundColor(.accentGold)
                    .transition(.opacity.combined(with: .scale))
            }
            
            StrengthBar(
                strength: PasswordStrengthEvaluator.evaluate(password: password.value),
                width: 44, height: 8
            )
            .padding(.trailing, 6)
            
            Button(action: {
                passwordStore.toggleFavorite(for: password)
            }) {
                Image(systemName: password.isFavorite ?? false ? "star.fill" : "star")
                    .foregroundColor(password.isFavorite ?? false ? .yellow : .gray)
                    .font(.title3)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(Color.backgroundGray)
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.subtleGray, lineWidth: 1)
        )
    }

    private func copyToClipboard() {
        #if os(iOS)
        UIPasteboard.general.string = password.value
        #endif
        withAnimation {
            showCopiedMessage = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                showCopiedMessage = false
            }
        }
    }
}

struct PopoverSourceView: UIViewRepresentable {
    @Binding var sourceView: UIView?
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        DispatchQueue.main.async {
            self.sourceView = view
        }
        return view
    }
    func updateUIView(_ uiView: UIView, context: Context) {}
}


// MARK: - Password List Tab with Search, Strength Bar, Sort
struct PasswordsView: View {
    @EnvironmentObject var passwordStore: PasswordStore
    @State private var isAuthenticated = false
    @State private var showAuthError = false
    @State private var authErrorMessage = ""
    @State private var searchText = ""
    
    // State for editing
    @State private var passwordToEdit: PasswordStore.SavedPassword?
    @State private var newPasswordName = ""
    @State private var showEditErrorAlert = false
    
    // State for adding
    @State private var showAddAlert = false
    @State private var newPasswordToAddName = ""
    @State private var newPasswordToAddValue = ""
    @State private var showAddErrorAlert = false

    // State for export flow
    @State private var showSubscriptionSheet = false
    @State private var showExportPassphraseAlert = false
    @State private var exportPassphrase = ""
    @State private var confirmExportPassphrase = ""
    @State private var popoverSourceView: UIView?
    @State private var showInProgressOverlay = false
    @State private var showExportResultSheet = false
    @State private var exportResult: Result<URL, Error>?
    
    // State for managing the authentication context
    @State private var authContext = LAContext()
    
    private var isEditingBinding: Binding<Bool> {
        Binding(
            get: { passwordToEdit != nil },
            set: { isShowing in
                if !isShowing {
                    passwordToEdit = nil
                }
            }
        )
    }

    var filteredPasswords: [PasswordStore.SavedPassword] {
        if searchText.isEmpty {
            return passwordStore.sortedPasswords
        }
        return passwordStore.sortedPasswords.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationView {
            ZStack {
                ZStack(alignment: .bottomTrailing) {
                    Group {
                        if isAuthenticated {
                            VStack(spacing: 0) {
                                HStack {
                                    HStack {
                                        Image(systemName: "magnifyingglass")
                                            .foregroundColor(.gray)
                                        TextField("Search passcodes", text: $searchText)
                                            .padding(.vertical, 10)
                                    }
                                    .padding(.horizontal, 8)
                                    .background(Color(UIColor.systemGray6))
                                    .cornerRadius(12)

                                    Menu {
                                        ForEach(PasswordStore.PasswordSortOrder.allCases, id: \.self) { order in
                                            Button(order.rawValue) {
                                                withAnimation(.easeInOut) {
                                                    passwordStore.sortOrder = order
                                                }
                                            }
                                        }
                                    } label: {
                                        Image(systemName: "arrow.up.arrow.down")
                                            .font(.title2)
                                            .foregroundColor(.accentGold)
                                    }
                                }
                                .padding([.horizontal, .top])
                                .padding(.bottom, 8)
                                
                                if filteredPasswords.isEmpty {
                                    if passwordStore.savedPasswords.isEmpty {
                                        EmptyStateView(
                                            iconName: "lock.doc.fill",
                                            title: "Vault is Empty",
                                            description: "Tap the '+' button below to add your first passcode."
                                        )
                                    } else {
                                        EmptyStateView(
                                            iconName: "magnifyingglass",
                                            title: "No Results Found",
                                            description: "Try searching for something else."
                                        )
                                    }
                                } else {
                                    ScrollView {
                                        LazyVStack {
                                            ForEach(filteredPasswords) { pwd in
                                                PasswordRowView(password: pwd)
                                                    .contextMenu {
                                                        Button {
                                                            if !SecurityManager.shared.isPremium() {
                                                                showSubscriptionSheet = true
                                                            } else {
                                                                passwordToEdit = pwd
                                                            }
                                                        } label: {
                                                            Label("Edit Name", systemImage: "pencil")
                                                        }

                                                        Button {
                                                            passwordStore.toggleFavorite(for: pwd)
                                                        } label: {
                                                            Label(pwd.isFavorite ?? false ? "Unfavorite" : "Favorite", systemImage: pwd.isFavorite ?? false ? "star.slash" : "star")
                                                        }

                                                        Button(role: .destructive) {
                                                            if !SecurityManager.shared.isPremium() {
                                                                showSubscriptionSheet = true
                                                            } else {
                                                                withAnimation(.easeOut(duration: 0.3)) {
                                                                    passwordStore.remove(password: pwd)
                                                                }
                                                            }
                                                        } label: {
                                                            Label("Delete Passcode", systemImage: "trash")
                                                        }
                                                    }
                                                    .transition(.scale.combined(with: .opacity))
                                            }
                                        }
                                        .padding()
                                    }
                                }
                            }
                            .navigationTitle("Vault")
                            .toolbar {
                                ToolbarItem(placement: .navigationBarTrailing) {
                                    Button(action: {
                                        if !SecurityManager.shared.isPremium() {
                                            showSubscriptionSheet = true
                                        } else {
                                            exportPassphrase = ""
                                            confirmExportPassphrase = ""
                                            showExportPassphraseAlert = true
                                        }
                                    }) {
                                        Image(systemName: "square.and.arrow.up")
                                            .foregroundColor(.accentGold)
                                            .background(PopoverSourceView(sourceView: $popoverSourceView))
                                    }
                                }
                            }
                        } else {
                            VStack(spacing: 16) {
                                Image(systemName: "faceid")
                                    .font(.system(size: 44))
                                    .foregroundColor(.accentGold)
                                Text("Unlock to view saved passcodes")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                Button("Unlock with Face ID") {
                                    authenticate()
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.accentGold)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .navigationTitle("Vault")
                        }
                    }
                    
                    if isAuthenticated {
                        Button(action: {
                            if passwordStore.savedPasswords.count >= 5 && !SecurityManager.shared.isPremium() {
                                showSubscriptionSheet = true
                            } else {
                                newPasswordToAddName = ""
                                newPasswordToAddValue = ""
                                showAddAlert = true
                            }
                        }) {
                            Image(systemName: "plus")
                                .font(.title.weight(.semibold))
                                .padding()
                                .background(.ultraThinMaterial)
                                .foregroundColor(.accentGold)
                                .clipShape(Circle())
                                .shadow(radius: 4, x: 0, y: 4)
                        }
                        .padding()
                        .transition(.scale.combined(with: .opacity))
                    }
                }
                
                if showInProgressOverlay {
                    StatusOverlayView(status: .constant(.inProgress("Encrypting..."))) {}
                }
            }
            .onAppear {
                if !isAuthenticated {
                    authenticate()
                }
            }
            .onDisappear {
                authContext.invalidate()
                authContext = LAContext()
            }
            .onChange(of: passwordToEdit) { oldValue, newValue in
                if let password = newValue {
                    newPasswordName = password.name
                }
            }
            .alert(isPresented: $showAuthError) {
                Alert(
                    title: Text("Authentication Failed"),
                    message: Text(authErrorMessage),
                    dismissButton: .default(Text("OK"))
                )
            }
            .alert("Edit Passcode Name", isPresented: isEditingBinding, presenting: passwordToEdit) { password in
                TextField("New name", text: $newPasswordName)
                Button("Save") {
                    if !passwordStore.update(password: password, with: newPasswordName) {
                        showEditErrorAlert = true
                    }
                    passwordToEdit = nil
                }
                Button("Cancel", role: .cancel) {
                    passwordToEdit = nil
                }
            } message: { password in
                Text("Enter a new name for \"\(password.name)\".")
            }
            .alert("Name Exists", isPresented: $showEditErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("A passcode with this name already exists in your vault.")
            }
            .alert("Add New Passcode", isPresented: $showAddAlert) {
                TextField("Name (e.g., Google)", text: $newPasswordToAddName)
                SecureField("Password", text: $newPasswordToAddValue)
                Button("Save") {
                    withAnimation(.spring()) {
                        if !passwordStore.add(name: newPasswordToAddName, value: newPasswordToAddValue) {
                            showAddErrorAlert = true
                        }
                    }
                }
                .disabled(newPasswordToAddName.isEmpty || newPasswordToAddValue.isEmpty)
                Button("Cancel", role: .cancel) {}
            }
            .alert("Entry Exists", isPresented: $showAddErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("A passcode with this name or value already exists in your vault.")
            }
            .alert("Create Secure Backup", isPresented: $showExportPassphraseAlert, actions: {
                SecureField("Enter passphrase", text: $exportPassphrase)
                SecureField("Confirm passphrase", text: $confirmExportPassphrase)
                Button("Export") {
                    if !exportPassphrase.isEmpty && exportPassphrase == confirmExportPassphrase {
                        triggerExport()
                    }
                }
                .disabled(exportPassphrase.isEmpty || exportPassphrase != confirmExportPassphrase)
                Button("Cancel", role: .cancel) {}
            }, message: {
                Text("Your vault will be encrypted. Keep the passphrase safe — it cannot be recovered.")
            })
            .sheet(isPresented: $showSubscriptionSheet) {
                SubscriptionView()
            }
            .sheet(isPresented: $showExportResultSheet, onDismiss: {
                exportResult = nil
            }) {
                if let result = exportResult {
                    ExportResultView(
                        result: result,
                        onDismiss: { showExportResultSheet = false },
                        onShare: { url in
                            if let sourceView = popoverSourceView {
                                showShareSheet(url: url, source: sourceView)
                            }
                        }
                    )
                }
            }
        }
    }

    private func triggerExport() {
        showInProgressOverlay = true
        
        passwordStore.exportPasswords(with: exportPassphrase) { result in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { // UX delay
                showInProgressOverlay = false
                self.exportResult = result
                showExportResultSheet = true
            }
        }
    }

    private func authenticate() {
        var error: NSError?
        let reason = "Authenticate to view your saved passcodes."
        if authContext.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            authContext.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authError in
                DispatchQueue.main.async {
                    if success {
                        isAuthenticated = true
                    } else {
                        isAuthenticated = false
                        authErrorMessage = authError?.localizedDescription ?? "Unknown error."
                        showAuthError = true
                    }
                }
            }
        } else {
            isAuthenticated = false
            authErrorMessage = error?.localizedDescription ?? "Face ID / Touch ID not available."
            showAuthError = true
        }
    }
}
// MARK: - Strength Bar for Password Strength Indicator
struct StrengthBar: View {
    let strength: PasswordStrength
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: height / 2)
            .fill(strength.color)
            .frame(width: width, height: height)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.subtleGray, lineWidth: 1)
            )
    }
}
