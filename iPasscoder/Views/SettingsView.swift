//
//  SettingsView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 5/30/25.
//


import SwiftUI
import StoreKit

// --- MOVED: InfoRow is now a top-level struct for reusability ---
struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true) // Allow text to wrap
                .layoutPriority(1) // Give the label priority in layout
            Spacer()
            Text(value)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
    }
}

// MARK: - Developer View
struct DeveloperView: View {
    @AppStorage("developerModeEnabled") private var developerModeEnabled: Bool = false
    @EnvironmentObject var subscriptionManager: SubscriptionManager

    var body: some View {
        Form {
            Section(header: Text("Build Information")) {
                InfoRow(label: "Version", value: appVersion)
                InfoRow(label: "Build", value: buildNumber)
                InfoRow(label: "Build Date", value: buildDate)
            }
            
            Section(header: Text("Actions")) {
                Button(action: {
                    subscriptionManager.resetToNonPremium()
                }) {
                    HStack {
                        Image(systemName: "arrow.triangle.2.circlepath.circle")
                        Text("Revert to Non-Premium")
                    }
                    .foregroundColor(.accentGold)
                }
                Button(role: .destructive) {
                     developerModeEnabled = false
                } label: {
                    HStack {
                         Image(systemName: "xmark.circle.fill")
                         Text("Disable Developer Mode")
                    }
                    .foregroundColor(.red)
                }
            }
        }
        .navigationTitle("Developer")
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "N/A"
    }

    private var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "N/A"
    }
    
    private var buildDate: String {
        return "September 29, 2025 at 4:29 PM"
    }
}

// MARK: - IMPROVED: Subscription Info View
struct FeatureInfoRow: View {
    let icon: String
    let title: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.accentGold)
                .frame(width: 30)
            Text(title)
                .font(.headline)
            Spacer()
        }
    }
}

struct SubscriptionInfoView: View {
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @Environment(\.dismiss) var dismiss
    @State private var pulse = false

    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [Color.backgroundGray, Color.subtleGray.opacity(0.3)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // --- START: Dynamic Premium Card ---
                        if let transaction = subscriptionManager.activeTransaction {
                            let isTrial = transaction.offer?.type == .introductory
                            
                            // Premium Member Card
                            VStack(spacing: 12) {
                                Image(systemName: isTrial ? "hourglass" : "crown.fill")
                                    .font(.system(size: 44))
                                    .foregroundColor(.accentGold)
                                    .shadow(color: .accentGold.opacity(0.5), radius: 10)
                                    .scaleEffect(pulse ? 1.1 : 1.0)
                                    .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: pulse)
                                
                                Text(isTrial ? "Premium Trial" : "Premium Member")
                                    .font(.title.weight(.heavy))
                                
                                Text(isTrial ? "You are currently on a free trial." : "Thank you for your support!")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(24)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
                            .padding(.horizontal)
                            .padding(.top)
                        }
                        // --- END: Dynamic Premium Card ---

                        // Unlocked Features Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Unlocked Features")
                                .font(.headline)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                            
                            VStack(spacing: 16) {
                                FeatureInfoRow(icon: "sparkles", title: "Unlimited Passcodes")
                                Divider()
                                FeatureInfoRow(icon: "shield.lefthalf.filled", title: "Unlimited 2FA Accounts")
                                Divider()
                                FeatureInfoRow(icon: "icloud.and.arrow.up.fill", title: "Encrypted Backups")
                            }
                            .padding()
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .padding(.horizontal)
                        }

                        // Subscription Details Section
                        if let product = subscriptionManager.activeProduct, let transaction = subscriptionManager.activeTransaction {
                             // --- START: Dynamic Subscription Details ---
                            let isTrial = transaction.offer?.type == .introductory
                            
                             VStack(alignment: .leading, spacing: 16) {
                                Text("Subscription Details")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal)
                                 
                                 VStack(alignment: .leading, spacing: 16) {
                                     InfoRow(label: "Current Plan", value: product.displayName)
                                     Divider()
                                     InfoRow(label: "Price", value: isTrial ? "Free until trial ends" : product.displayPrice)
                                     if let expiryDate = transaction.expirationDate {
                                         Divider()
                                         InfoRow(label: isTrial ? "Trial Ends On" : "Next Billing Date", value: expiryDate.formatted(date: .long, time: .omitted))
                                     }
                                 }
                                 .padding()
                                 .background(.ultraThinMaterial)
                                 .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                 .padding(.horizontal)
                             }
                             // --- END: Dynamic Subscription Details ---
                        }
                        
                        // Manage Button is now part of the scroll view
                        Button(action: {
                            Task {
                                 if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                                    try? await AppStore.showManageSubscriptions(in: windowScene)
                                 }
                             }
                        }) {
                            Text("Manage in App Store")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.accentGold)
                                .cornerRadius(16)
                                .shadow(color: Color.accentGold.opacity(0.4), radius: 8, y: 4)
                        }
                        .padding()
                        
                        Spacer()
                    }
                }
            }
            .navigationTitle("Your Subscription")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                pulse = true
            }
        }
    }
}


// MARK: - Settings View
struct SettingsView: View {
    @AppStorage("useFaceID") var useFaceID: Bool = false
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    @AppStorage("developerModeEnabled") private var developerModeEnabled: Bool = false
    @EnvironmentObject var passwordStore: PasswordStore
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @State private var showSubscriptionSheet = false
    @State private var showSubscriptionInfoSheet = false
    @State private var showDeleteVaultAlert = false
    
    // --- NEW: State for the glowing animation ---
    @State private var isGlowing = false
    
    @State private var showDocumentPicker = false
    @State private var showImportPassphraseAlert = false
    @State private var importFileURL: URL?
    @State private var importPassphrase = ""
    @State private var showInProgressOverlay = false
    @State private var showImportResultSheet = false
    @State private var importResult: Result<Int, Error>?


    var body: some View {
        NavigationView {
            ZStack {
                Form {
                    Section(header: Text("Appearance & Security").foregroundColor(.accentGold)) {
                        Toggle("Require Face ID", isOn: $useFaceID)
                            .tint(.accentGold)
                        Toggle("Dark Theme", isOn: $isDarkMode)
                            .tint(.accentGold)
                            .onChange(of: isDarkMode) { oldValue, newValue in
                                changeAppIcon(to: newValue ? "AppIcon-Dark" : nil)
                            }
                    }

                    Section(header: Text("Premium").foregroundColor(.accentGold)) {
                        switch subscriptionManager.status {
                        case .subscribed, .inTrial:
                            Button(action: {
                                showSubscriptionInfoSheet = true
                            }) {
                                HStack {
                                    Image(systemName: "checkmark.seal.fill")
                                        .foregroundColor(.accentGold)
                                    Text("Premium Activated")
                                        .fontWeight(.bold)
                                        .foregroundColor(.accentGold)
                                        .shadow(color: .accentGold, radius: isGlowing ? 8 : 0)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(.secondary)
                                }
                            }
                        case .notSubscribed, .unknown:
                            Button(action: {
                                showSubscriptionSheet = true
                            }) {
                                HStack {
                                    Image(systemName: "star.fill")
                                        .foregroundColor(.yellow)
                                    Text("Unlock Premium Features")
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }

                    Section(header: Text("General").foregroundColor(.accentGold)) {
                        Button(action: {
                            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                                SKStoreReviewController.requestReview(in: windowScene)
                            }
                        }) {
                            HStack {
                                Image(systemName: "hand.thumbsup.fill")
                                Text("Rate iPasscoder")
                            }
                        }
                        
                        Button(action: {
                            if subscriptionManager.status == .notSubscribed {
                                showSubscriptionSheet = true
                            } else {
                                showDocumentPicker = true
                            }
                        }) {
                            HStack {
                                Image(systemName: "square.and.arrow.down")
                                Text("Import Passcodes")
                            }
                        }

                        Button(action: {
                            let email = "youssefahmedkeram@gmail.com"
                            let subject = "iPasscoder Support Request"
                            let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "N/A"
                            let deviceType = UIDevice.current.model
                            let iOSVersion = UIDevice.current.systemVersion
                            let body = "\n\n\n--- Tech Info ---\nApp Version: \(appVersion)\nDevice: \(deviceType)\niOS Version: \(iOSVersion)"
                            
                            var urlComponents = URLComponents(string: "mailto:\(email)")
                            urlComponents?.queryItems = [
                                URLQueryItem(name: "subject", value: subject),
                                URLQueryItem(name: "body", value: body)
                            ]
                            
                            if let url = urlComponents?.url {
                                UIApplication.shared.open(url)
                            }
                        }) {
                            HStack {
                                Image(systemName: "envelope.fill")
                                Text("Contact Us")
                            }
                        }

                        NavigationLink(destination: AboutView()) {
                            HStack {
                                Image(systemName: "info.circle")
                                Text("About")
                            }
                        }
                    }
                    .foregroundColor(.accentGold)
                    
                    Section(header: Text("Data Management").foregroundColor(.accentGold)) {
                        Button(role: .destructive, action: {
                            if subscriptionManager.status == .subscribed || subscriptionManager.status == .inTrial {
                                showDeleteVaultAlert = true
                            } else {
                                showSubscriptionSheet = true
                            }
                        }) {
                            HStack {
                                Image(systemName: "trash.fill")
                                Text("Delete Vault")
                            }
                        }
                    }
                    
                    if developerModeEnabled {
                        Section(header: Text("Developer").foregroundColor(.accentGold)) {
                            NavigationLink(destination: DeveloperView()) {
                                HStack {
                                    Image(systemName: "ladybug.fill")
                                        .foregroundColor(.red)
                                    Text("Developer Options")
                                }
                            }
                        }
                    }
                }
                
                if showInProgressOverlay {
                    StatusOverlayView(status: .constant(.inProgress("Decrypting..."))) {}
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showSubscriptionSheet) {
                SubscriptionView()
            }
            .sheet(isPresented: $showSubscriptionInfoSheet) {
                SubscriptionInfoView()
            }
            .sheet(isPresented: $showDocumentPicker) {
                DocumentPicker(fileURL: $importFileURL)
            }
            .onChange(of: importFileURL) { oldValue, newValue in
                if newValue != nil {
                    importPassphrase = ""
                    showImportPassphraseAlert = true
                }
            }
            .alert("Enter Passphrase", isPresented: $showImportPassphraseAlert, actions: {
                SecureField("Passphrase", text: $importPassphrase)
                Button("Import") {
                    triggerImport()
                }
                Button("Cancel", role: .cancel) {
                    importFileURL = nil
                }
            }, message: {
                Text("Enter the passphrase for the encrypted backup file.")
            })
            .alert("Delete Vault?", isPresented: $showDeleteVaultAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    passwordStore.deleteAllData()
                }
            } message: {
                Text("Are you sure you want to delete your entire vault? This action cannot be undone.")
            }
            .sheet(isPresented: $showImportResultSheet) {
                if let result = importResult {
                    ImportResultView(
                        result: result,
                        onDismiss: {
                            showImportResultSheet = false
                            importFileURL = nil
                            importPassphrase = ""
                        }
                    )
                }
            }
            .onAppear {
                isGlowing = true
            }
            .animation(Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isGlowing)
        }
    }
    
    private func triggerImport() {
        guard let url = importFileURL else { return }
        showInProgressOverlay = true
        
        passwordStore.importPasswords(from: url, with: importPassphrase) { result in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { // UX delay
                showInProgressOverlay = false
                self.importResult = result
                showImportResultSheet = true
            }
        }
    }
    
    func changeAppIcon(to name: String?) {
        UIApplication.shared.setAlternateIconName(name) { error in
            if let error = error {
                print("Error changing app icon: \(error.localizedDescription)")
            } else {
                print("App icon changed successfully to \(name ?? "default")")
            }
        }
    }
}

// MARK: - Final About View
struct AboutView: View {
    let appVersion = "Version " + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")
    @AppStorage("developerModeEnabled") private var developerModeEnabled: Bool = false
    @State private var tapCount = 0
    @State private var showDevModeAlert = false

    private var appIcon: UIImage? {
        if let iconsDictionary = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any],
           let primaryIconsDictionary = iconsDictionary["CFBundlePrimaryIcon"] as? [String: Any],
           let iconFiles = primaryIconsDictionary["CFBundleIconFiles"] as? [String],
           let lastIcon = iconFiles.last {
            return UIImage(named: lastIcon)
        }
        return nil
    }

    var body: some View {
        Form {
            Section {
                HStack {
                    Spacer()
                    VStack(spacing: 16) {
                        if let uiImage = appIcon {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 100, height: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                                .shadow(radius: 6)
                                .onTapGesture { handleTap() }
                        }
                        
                        Text("iPasscoder")
                            .font(.title.weight(.bold))
                        
                        Text(appVersion)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding(.vertical)
            }
            .listRowBackground(Color.clear)

            Section(header: Text("Resources")) {
                Link(destination: URL(string: "https://daffy-pig-e2c.notion.site/Terms-of-Use-iPasscoder-276419d040118098a6a9e29ad3e330f9")!) {
                    Label("Terms of Use", systemImage: "doc.text.fill")
                }
                Link(destination: URL(string: "https://daffy-pig-e2c.notion.site/Privacy-Policy-iPasscoder-276419d071bf94e71f3fddbc65")!) {
                    Label("Privacy Policy", systemImage: "hand.raised.fill")
                }
                Link(destination: URL(string: "https://github.com/youssefkairum")!) {
                    Label("Developer Website", systemImage: "safari.fill")
                }
            }
            .tint(.accentGold)
            
            Section {
                HStack {
                    Spacer()
                    Text("© 2025 Youssef Keram. All rights reserved.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
            .listRowBackground(Color.clear)
        }
        .navigationTitle("About")
        .alert("Developer Mode Unlocked", isPresented: $showDevModeAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Developer options are now available in the Settings menu.")
        }
    }
    
    private func handleTap() {
        tapCount += 1
        if !developerModeEnabled && tapCount >= 10 {
            developerModeEnabled = true
            showDevModeAlert = true
            tapCount = 0
        }
    }
}


























